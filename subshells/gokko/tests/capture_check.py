"""Capture Gokko's actual independent entries on fresh private desktops."""
import argparse
import json
from pathlib import Path
import sys
import time

sys.path.insert(0,str(Path(__file__).resolve().parents[3]/"tools"))
from ryostore_tools.desktop import Desktop

STATES={"subshell":["desktop","control-center","widgets"],"bar":["desktop","control-center","calendar"],"dock":["desktop","hover","compact"],"launcher":["home","apps","emoji"]}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root",type=Path,required=True)
    parser.add_argument("--output",type=Path,required=True)
    parser.add_argument("--wallpaper",type=Path,default=Path(__file__).with_name("capture-wallpaper.svg"))
    parser.add_argument("--quickshell",default="qs")
    parser.add_argument("modes",nargs="*",choices=list(STATES))
    args=parser.parse_args()
    item=Path(__file__).resolve().parents[1]
    output=args.output.resolve();output.mkdir(parents=True,exist_ok=True)
    artifacts=json.loads((output/"capture.json").read_text()).get("artifacts",{}) if (output/"capture.json").is_file() else {}
    for mode in args.modes or list(STATES):
        with Desktop(args.ryoku_root,item,geometry=(1920,1080)) as desktop:
            print("Artifacts:",desktop.root,flush=True);artifacts[mode]=str(desktop.root)
            env={k:v for k,v in desktop.home(mode).items() if not k.startswith("LITHIC_")}
            env.update(GOKKO_CAPTURE_MODE=mode,GOKKO_CAPTURE_WALLPAPER=str(args.wallpaper.resolve()),QS_DISABLE_DMABUF="1")
            case=Path(env["HOME"]).parent
            config=Path(env["XDG_CONFIG_HOME"])/"ryoku";config.mkdir(parents=True)
            (config/"shell.json").write_text(json.dumps({"subshell":"gokko" if mode=="subshell" else "","barStyle":"gokko" if mode in ("subshell","bar") else "orpheus","theme":{"design":"lithic","colours":"ryoku","contrast":"standard","tint":"off"}}))
            (config/"matugen.json").write_text(json.dumps({"mode":"dark"}))
            desktop.run(["gsettings","set","org.gnome.desktop.interface","icon-theme","Papirus-Dark"],env=env)
            names=["Scene","bar","dock","launcher"] if mode=="subshell" else [mode]
            creates="\n".join('create("'+str(item/"qml"/("Scene.qml" if name=="Scene" else name+"/Main.qml"))+'", "'+name+'");' for name in names)
            qml=case/"shell.qml";qml.write_text(Path(__file__).with_name("capture.qml").read_text().replace("// CREATE_ENTRIES",creates))
            log=case/"qs.log";qs=desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
            try:
                desktop.wait(lambda:"GOKKO_CAPTURE_READY" in log.read_text(),qs,"Capture entries failed; see "+str(log),seconds=60)
                if mode=="launcher":
                    desktop.wait(lambda:json.loads(desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","gokko-capture","launcherState"],env=env).stdout).get("icon"),qs,"Application icons did not load")
                group=output/mode;group.mkdir(exist_ok=True)
                window=desktop.run(["xdotool","search","--name","niri"]).stdout.splitlines()[0]
                for state in STATES[mode]:
                    desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","gokko-capture","state",state],env=env)
                    desktop.run(["xdotool","mousemove","--window",window,"960" if state=="hover" else "1850","1035" if state=="hover" else "950"])
                    time.sleep(1.5)
                    if mode=="bar" and state=="calendar":
                        desktop.run(["xdotool","mousemove","--window",window,"1850","14","click","1"]);time.sleep(1)
                    if mode=="launcher" and state=="home":
                        desktop.run(["wtype","fire"],env=env);time.sleep(.5)
                    if mode=="launcher":
                        print(desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","gokko-capture","launcherState"],env=env).stdout,flush=True)
                    region=None
                    if mode=="bar":region={"desktop":"0,0 1920x72","control-center":"1480,0 440x640","calendar":"1420,0 500x430"}[state]
                    if mode=="dock":region="560,850 800x230"
                    if mode=="launcher":region={"home":"600,365 720x255","apps":"600,110 720x610","emoji":"600,175 720x515"}[state]
                    desktop.screenshot(group/(state+".png"),region)
                    print(mode,state,flush=True)
            finally:desktop.stop(qs)
            errors=[line for line in log.read_text().splitlines() if any(word in line for word in ("ReferenceError:","TypeError:","Binding loop detected","Cannot assign to"))]
            if errors:raise RuntimeError("\n".join(errors))
    (output/"capture.json").write_text(json.dumps({"resolution":[1920,1080],"capture":"real native output or direct grim region; no compositing","wallpaper":str(args.wallpaper.resolve()),"style":"lithic","colours":"ryoku","contrast":"standard","tint":"off","mode":"dark","quickshell":args.quickshell,"artifacts":artifacts},indent=2)+"\n")

if __name__=="__main__":main()
