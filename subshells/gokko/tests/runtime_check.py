"""Run independent Gokko entries on fresh private native desktops."""
import argparse
import json
from pathlib import Path
import sys
import tempfile

sys.path.insert(0,str(Path(__file__).resolve().parents[3] / "tools"))
from ryostore_tools.desktop import Desktop

MODES = {"host":["host"],"launcher":["launcher"],"dock":["dock"],"bar":["bar"],"routing":["bar"],"extras":["Scene"],"full":["Scene","bar","dock","launcher"],"settings":["Scene","bar","dock","launcher"],"mix":["Scene","dock","launcher"]}

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root",type=Path,required=True)
    parser.add_argument("--item-root",type=Path,default=Path(__file__).resolve().parents[1])
    parser.add_argument("--quickshell",default="qs")
    parser.add_argument("modes",nargs="*",choices=list(MODES))
    args=parser.parse_args()
    core=args.ryoku_root.resolve(); item=args.item_root.resolve()
    result=Path(tempfile.mkdtemp(prefix="gokko-runtime-")); cases={}
    print("Artifacts:",result,flush=True)
    for mode in args.modes or list(MODES):
        with Desktop(core,item) as desktop:
            env=desktop.home(mode); env["GOKKO_TEST_MODE"]=mode
            case=Path(env["HOME"]).parent; cases[mode]=str(case)
            config=Path(env["XDG_CONFIG_HOME"])/"ryoku"; config.mkdir(parents=True)
            (config/"shell.json").write_text(json.dumps({"subshell":"gokko" if "Scene" in MODES[mode] or mode=="host" else "","barStyle":"gokko" if "bar" in MODES[mode] else "orpheus"}))
            if mode=="host":
                state=Path(env["XDG_STATE_HOME"])/"ryoku/store";state.mkdir(parents=True)
                (state/"shells.json").write_text(json.dumps({"schema":1,"subshell":"gokko","active":"orpheus","items":[{"id":"gokko","category":"subshells","source":"store","prepared":True,"inUse":True,"entry":str(item/"qml/bar/Main.qml"),"subshellEntry":str(item/"qml/Scene.qml"),"frameHost":"primary","subshellOwns":["widgets"]}]}))
            creates="\n".join('create("'+str(core/"ryoku/shell/quickshell/shell/modules/subshell/Host.qml" if name=="host" else item/"qml"/("Scene.qml" if name=="Scene" else name+"/Main.qml"))+'", "'+name+'");' for name in MODES[mode])
            qml=case/"shell.qml";qml.write_text(Path(__file__).with_name("runtime.qml").read_text().replace("// CREATE_ENTRIES",creates))
            log=case/"qs.log";qs=desktop.shell_process([args.quickshell,"-p",str(qml),"--no-color"],log,env=env)
            try:
                desktop.wait(lambda:"GOKKO_READY" in log.read_text() or "GOKKO_FAIL" in log.read_text(),qs,"Entries did not load; see "+str(log),seconds=60)
                if "GOKKO_FAIL" in log.read_text():raise RuntimeError(log.read_text()[-4000:])
                layers=desktop.layers();(case/"layers.json").write_text(json.dumps(layers,indent=2))
                namespaces={row["namespace"] for row in layers}-{"gokko-test-canvas"}
                expected={"macbar"} if "bar" in MODES[mode] else set()
                if "dock" in MODES[mode]:expected.add("macdock")
                if "launcher" in MODES[mode]:expected.add("macspot")
                assert namespaces==expected,(namespaces,expected)
                if "launcher" in MODES[mode]:
                    assert any(row["namespace"]=="macspot" and row["keyboard_interactivity"]=="Exclusive" for row in layers),layers
                    typer=desktop.spawn(["wtype","-s","100","-d","30","fire","-s","30000"],env=env)
                    try:
                        desktop.wait(lambda:desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","gokko-test","query"],env=env).stdout.strip().strip('"')=="fire",typer,"Native Spotlight input was not accepted")
                    finally:desktop.stop(typer)
                desktop.screenshot(case/"screenshot.png")
                desktop.run([args.quickshell,"ipc","--pid",str(qs.pid),"call","gokko-test","proceed"],env=env)
                qs.wait(timeout=30)
            finally:desktop.stop(qs)
            output=log.read_text()
            bad=[line for line in output.splitlines() if any(word in line for word in ("GOKKO_FAIL","ReferenceError:","TypeError:","Binding loop detected","Cannot assign to","Cannot use same item"))]
            if qs.returncode or "GOKKO_DONE" not in output or bad:raise RuntimeError(str(log)+"\n"+"\n".join(bad))
            assert not desktop.layers(),"Layers survived unload"
            print(mode,"PASS",flush=True)
    (result/"result.json").write_text(json.dumps({"passed":args.modes or list(MODES),"cases":cases,"itemRoot":str(item),"windowManagerSnapshot":"fixture","quickshell":args.quickshell},indent=2)+"\n")

if __name__=="__main__":main()
