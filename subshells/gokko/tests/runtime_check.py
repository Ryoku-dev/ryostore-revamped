"""Run source entries on a private nested compositor, never the user's session."""
import argparse
import os
import pathlib
from pathlib import Path
import subprocess
import tempfile
import time
import json
import signal

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ryoku-root", type=Path, required=True)
parser.add_argument("--item-root", type=Path, default=Path(__file__).resolve().parents[1])
parser.add_argument("--quickshell", default="qs", help="optional isolated build to test instead of the installed qs")
parser.add_argument("modes", nargs="*", choices=["launcher", "dock", "bar", "full", "host", "settings", "mix"])
args = parser.parse_args()
core = args.ryoku_root.resolve()
item = args.item_root.resolve()
qt_modules = str(Path.home() / ".local/lib/qt6/qml")
if not (core / "ryoku/shell/quickshell/shell/services/Config.qml").is_file():
    parser.error("--ryoku-root must point to the matching Ryoku source checkout")

base=pathlib.Path(tempfile.mkdtemp(prefix='gokko-runtime-'))
runtime=base/'run';runtime.mkdir(mode=0o700)
home=base/'home';home.mkdir()
env=os.environ.copy()
host_wayland=pathlib.Path(env.get('XDG_RUNTIME_DIR','/run/user/1000'))/env.get('WAYLAND_DISPLAY','wayland-1')
for key in list(env):
    if key.startswith(('RYOKU_','QS_','NIRI_','HYPRLAND_')): env.pop(key)
env.update(HOME=str(home),XDG_CONFIG_HOME=str(home/'.config'),XDG_DATA_HOME=str(home/'.local/share'),
    XDG_CACHE_HOME=str(home/'.cache'),XDG_STATE_HOME=str(home/'.local/state'),
    XDG_RUNTIME_DIR=str(runtime),WAYLAND_DISPLAY=str(host_wayland),DISPLAY='',
    QML_IMPORT_PATH=str(item/'qml')+':'+str(core/'ryoku/shell/quickshell')+':'+qt_modules,
    QT_QUICK_CONTROLS_STYLE='Basic',QT_QPA_PLATFORM='wayland',NO_COLOR='1',QT_QPA_PLATFORMTHEME='',QT_NO_XDG_DESKTOP_PORTAL='1',GTK_USE_PORTAL='0')
env['QML2_IMPORT_PATH']=env['QML_IMPORT_PATH']
busconfig=base/'bus.conf'
busconfig.write_text('<busconfig><type>session</type><listen>unix:tmpdir='+str(runtime)+'</listen><auth>EXTERNAL</auth><policy context="default"><allow send_destination="*" eavesdrop="true"/><allow receive_sender="*" eavesdrop="true"/><allow own="*"/></policy></busconfig>')
bus=subprocess.Popen(['dbus-daemon','--nofork','--print-address=1','--config-file='+str(busconfig)],env=env,stdout=subprocess.PIPE,stderr=subprocess.DEVNULL,text=True)
env['DBUS_SESSION_BUS_ADDRESS']=bus.stdout.readline().strip()
config=base/'niri.kdl'
config.write_text('output "winit" { mode "1280x800"; }\nanimations { off; }\nhotkey-overlay { skip-at-startup; }\n')
niri_log=(base/'niri.log').open('w')
proc=subprocess.Popen(['niri','-c',str(config)],env=env,stdout=niri_log,stderr=subprocess.STDOUT,start_new_session=True)
print('Artifacts:',base,flush=True)
try:
    deadline=time.monotonic()+10
    while time.monotonic()<deadline and proc.poll() is None:
        sockets=list(runtime.glob('wayland-*'))
        sockets=[p for p in sockets if not p.name.endswith('.lock')]
        ipc=list(runtime.glob('niri.*.sock'))
        if sockets and ipc: break
        time.sleep(.1)
    else:
        raise RuntimeError('Nested compositor did not start: '+(base/'niri.log').read_text()[-5000:])
    env.update(WAYLAND_DISPLAY=sockets[0].name,NIRI_SOCKET=str(ipc[0]))
    item=str(item)
    modes=args.modes or ['host','launcher','dock','bar','full','settings','mix']
    for mode in modes:
        case=base/mode;case.mkdir()
        case_env=env.copy()
        case_home=case/'home';case_home.mkdir()
        case_env.update(HOME=str(case_home),XDG_CONFIG_HOME=str(case_home/'.config'),
            XDG_DATA_HOME=str(case_home/'.local/share'),XDG_CACHE_HOME=str(case_home/'.cache'),
            XDG_STATE_HOME=str(case_home/'.local/state'))
        entries=['host'] if mode=='host' else ['Scene','dock','launcher'] if mode=='mix' else ['Scene','bar','dock','launcher'] if mode in ('full','settings') else [mode]
        case_env['GOKKO_TEST_MODE']=mode
        if mode=='host':
            configs=case_home/'.config/ryoku';configs.mkdir(parents=True)
            (configs/'shell.json').write_text(json.dumps({'subshell':'gokko','barStyle':'orpheus'}))
            state=case_home/'.local/state/ryoku/store';state.mkdir(parents=True)
            (state/'shells.json').write_text(json.dumps({'schema':1,'subshell':'gokko','active':'orpheus','items':[{'id':'gokko','category':'subshells','source':'store','prepared':True,'inUse':True,'entry':item+'/qml/bar/Main.qml','subshellEntry':item+'/qml/Scene.qml','frameHost':'primary','subshellOwns':['widgets']}] }))
        creates='\n'.join(f'create("{(str(core/"ryoku/shell/quickshell/shell/modules/subshell/Host.qml") if name=="host" else item+"/qml/"+("Scene.qml" if name=="Scene" else name+"/Main.qml"))}", "{name}");' for name in entries)
        harness=(Path(__file__).with_name('runtime.qml')).read_text().replace('// CREATE_ENTRIES', creates)
        qml=case/'shell.qml';qml.write_text(harness)
        log=(case/'qs.log').open('w')
        qs=subprocess.Popen([args.quickshell,'-p',str(qml),'--no-color'],env=case_env,stdout=log,stderr=subprocess.STDOUT,start_new_session=True)
        try:
            deadline=time.monotonic()+40
            while time.monotonic()<deadline and qs.poll() is None:
                if 'GOKKO_READY' in (case/'qs.log').read_text(): break
                time.sleep(.1)
            layers=subprocess.run(['niri','msg','-j','layers'],env=env,text=True,capture_output=True)
            (case/'layers.json').write_text(layers.stdout)
            subprocess.run(['niri','msg','action','screenshot-screen','--path',str(case/'screenshot.png')],env=env,capture_output=True,timeout=3)
            qs.wait(timeout=45)
        finally:
            if qs.poll() is None: os.killpg(qs.pid,signal.SIGTERM);qs.wait(timeout=4)
            log.close()
        output=(case/'qs.log').read_text()
        print(mode,'exit',qs.returncode,flush=True)
        print('\n'.join(l for l in output.splitlines() if any(k in l for k in ('ERROR','Error','ReferenceError','TypeError','GOKKO_','unavailable','Cannot','Unable')))[-10000:],flush=True)
        print('layers:',layers.stdout[:2000],flush=True)
        if qs.returncode != 0 or 'GOKKO_DONE' not in output or any(word in output for word in ('GOKKO_FAIL', 'ReferenceError:', 'TypeError:', 'Binding loop detected', 'Cannot assign to', 'Cannot use same item')):
            raise RuntimeError('Runtime case failed: '+mode)
        surfaces=json.loads(layers.stdout or "[]")
        namespaces={row["namespace"] for row in surfaces} - {"gokko-test-canvas"}
        expected={"launcher":{"macspot"},"dock":{"macdock"},"bar":{"macbar"},"host":set(),"full":{"macspot","macdock","macbar"},"settings":{"macspot","macdock","macbar"},"mix":{"macspot","macdock"}}[mode]
        if namespaces != expected:
            raise RuntimeError(f"{mode}: unexpected surfaces {namespaces}, expected {expected}")
        if 'launcher' in entries and not any(row['namespace']=='macspot' and row['keyboard_interactivity']=='Exclusive' for row in surfaces):
            raise RuntimeError(f'{mode}: Spotlight did not take focus when opened')
    (base/'result.json').write_text(json.dumps({'passed':modes,'itemRoot':item,'quickshell':args.quickshell,'windowManagerSnapshot':'fixture'},indent=2)+'\n')
finally:
    if proc.poll() is None: os.killpg(proc.pid,signal.SIGTERM);proc.wait(timeout=5)
    niri_log.close()
    bus.terminate();bus.wait(timeout=4)
