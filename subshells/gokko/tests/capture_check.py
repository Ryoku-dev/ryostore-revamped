"""Capture real Gokko surfaces on a private 1920x1080 X11/Wayland desktop.

No host compositor, settings, session bus or clipboard is used. Screenshots are
unretouched output frames. The neutral backdrop is authored beside this script.
"""
import argparse
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time


def wait_for(check, process, label, seconds=25):
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline and process.poll() is None:
        result = check()
        if result:
            return result
        time.sleep(.1)
    raise RuntimeError(label)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--ryoku-root", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--quickshell", default="qs")
    parser.add_argument("modes", nargs="*", choices=["subshell", "dock", "launcher", "bar"])
    args = parser.parse_args()
    core = args.ryoku_root.resolve()
    tests = Path(__file__).resolve().parent
    item = tests.parent
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    base = Path(tempfile.mkdtemp(prefix="gokko-capture-"))
    print("Artifacts:", base, flush=True)
    runtime = base / "run"
    runtime.mkdir(mode=0o700)
    home = base / "home"
    home.mkdir()
    env = {key: value for key, value in os.environ.items() if not key.startswith(("RYOKU_", "QS_", "NIRI_", "HYPRLAND_"))}
    qt_modules = str(Path.home() / ".local/lib/qt6/qml")
    env.update(HOME=str(home), XDG_RUNTIME_DIR=str(runtime), WAYLAND_DISPLAY="",
        XDG_CONFIG_HOME=str(home / ".config"), XDG_DATA_HOME=str(home / ".local/share"),
        XDG_CACHE_HOME=str(home / ".cache"), XDG_STATE_HOME=str(home / ".local/state"),
        QML_IMPORT_PATH=f"{item / 'qml'}:{core / 'ryoku/shell/quickshell'}:{qt_modules}",
        QT_QPA_PLATFORM="wayland", QT_QUICK_CONTROLS_STYLE="Basic", QT_QPA_PLATFORMTHEME="",
        QT_NO_XDG_DESKTOP_PORTAL="1", GTK_USE_PORTAL="0", WINIT_UNIX_BACKEND="x11", QS_DISABLE_DMABUF="1", GSETTINGS_BACKEND="keyfile",
        DBUS_SYSTEM_BUS_ADDRESS="unix:path=" + str(runtime / "no-system-bus"),
        GOKKO_CAPTURE_WALLPAPER=str(tests / "capture-wallpaper.svg"))
    env["QML2_IMPORT_PATH"] = env["QML_IMPORT_PATH"]
    config = base / "bus.conf"
    config.write_text('<busconfig><type>session</type><listen>unix:tmpdir=' + str(runtime) + '</listen><auth>EXTERNAL</auth><policy context="default"><allow send_destination="*"/><allow receive_sender="*"/><allow own="*"/></policy></busconfig>')
    processes = []
    logs = []
    try:
        xvfb = subprocess.Popen(["Xvfb", "-displayfd", "1", "-screen", "0", "1920x1080x24", "-nolisten", "tcp"], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        processes.append(xvfb)
        env["DISPLAY"] = ":" + xvfb.stdout.readline().strip()
        bus = subprocess.Popen(["dbus-daemon", "--nofork", "--print-address=1", "--config-file=" + str(config)], env=env, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        processes.append(bus)
        env["DBUS_SESSION_BUS_ADDRESS"] = bus.stdout.readline().strip()
        niri_config = base / "niri.kdl"
        niri_config.write_text('animations { off; }\nhotkey-overlay { skip-at-startup; }\n')
        log = (base / "niri.log").open("w")
        logs.append(log)
        compositor = subprocess.Popen(["niri", "-c", str(niri_config)], env=env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
        processes.append(compositor)
        wait_for(lambda: list(runtime.glob("niri.*.sock")), compositor, "Private compositor did not start")
        window = subprocess.check_output(["xdotool", "search", "--name", "niri"], env=env, text=True).splitlines()[0]
        subprocess.run(["xdotool", "windowsize", window, "1920", "1080"], env=env, check=True)
        env.update(WAYLAND_DISPLAY=next(p.name for p in runtime.glob("wayland-*") if not p.name.endswith(".lock")), NIRI_SOCKET=str(next(runtime.glob("niri.*.sock"))))
        time.sleep(1)
        for mode in args.modes or ["subshell", "dock", "launcher", "bar"]:
            case = base / mode
            case.mkdir()
            case_env = env.copy()
            case_home = case / "home"
            case_home.mkdir()
            gtk = case_home / ".config/gtk-3.0"
            gtk.mkdir(parents=True)
            (gtk / "settings.ini").write_text("[Settings]\ngtk-icon-theme-name=Papirus-Dark\n")
            subprocess.run(["gsettings", "set", "org.gnome.desktop.interface", "icon-theme", "Papirus-Dark"], env={**env, "HOME": str(case_home), "XDG_CONFIG_HOME": str(case_home / ".config")}, check=True)
            case_env.update(HOME=str(case_home), XDG_CONFIG_HOME=str(case_home / ".config"), XDG_DATA_HOME=str(case_home / ".local/share"), XDG_CACHE_HOME=str(case_home / ".cache"), XDG_STATE_HOME=str(case_home / ".local/state"), GOKKO_CAPTURE_MODE=mode)
            names = ["Scene", "bar", "dock", "launcher"] if mode == "subshell" else [mode]
            creates = "\n".join(f'create("{item}/qml/{"Scene.qml" if name == "Scene" else name + "/Main.qml"}", "{name}");' for name in names)
            qml = case / "shell.qml"
            qml.write_text((tests / "capture.qml").read_text().replace("// CREATE_ENTRIES", creates))
            qslog = case / "qs.log"
            log = qslog.open("w")
            logs.append(log)
            qs = subprocess.Popen([args.quickshell, "-p", str(qml), "--no-color"], env=case_env, stdout=log, stderr=subprocess.STDOUT, start_new_session=True)
            processes.append(qs)
            wait_for(lambda: "GOKKO_CAPTURE_READY" in qslog.read_text(), qs, "Capture entries did not load; see " + str(qslog))
            group = output / mode
            group.mkdir(exist_ok=True)
            states = {"subshell": ["desktop", "control-center", "widgets"], "dock": ["desktop", "hover", "compact"], "bar": ["desktop", "control-center", "calendar"], "launcher": ["home", "apps", "emoji"]}[mode]
            for state in states:
                subprocess.run([args.quickshell, "ipc", "-p", str(qml), "call", "gokko-capture", "state", state], env=case_env, check=True, capture_output=True)
                subprocess.run(["xdotool", "mousemove", "--window", window, "960" if state == "hover" else "1850", "1035" if state == "hover" else "950"], env=env, check=True)
                time.sleep(1.5)
                if mode == "bar" and state == "calendar":
                    subprocess.run(["xdotool", "mousemove", "--window", window, "1850", "14", "click", "1"], env=env, check=True)
                    time.sleep(1)
                if mode == "launcher" and state == "home":
                    subprocess.run(["wtype", "fire"], env=case_env, check=True)
                    time.sleep(1)
                layers = json.loads(subprocess.check_output(["niri", "msg", "-j", "layers"], env=env))
                expected = {"gokko-capture-background"} | ({"macbar", "macdock", "macspot"} if mode == "subshell" else {"macspot"} if mode == "launcher" else {"macdock"} if mode == "dock" else {"macbar"})
                if {layer["namespace"] for layer in layers} != expected:
                    raise RuntimeError(f"Unexpected surfaces for {mode}: {layers}")
                regions = {"dock": "560,850 800x230", "launcher": "560,110 800x800"}
                region = regions.get(mode)
                if mode == "bar":
                    region = {"desktop": "0,0 1920x72", "control-center": "1480,0 440x640", "calendar": "1420,0 500x610"}[state]
                command = ["grim"]
                if region:
                    command += ["-g", region]
                else:
                    command += ["-o", "winit"]
                subprocess.run([*command, str(group / (state + ".png"))], env=env, check=True)
                print(mode, state, flush=True)
            qs.terminate()
            qs.wait(timeout=5)
            text = qslog.read_text()
            if any(error in text for error in ("ReferenceError:", "TypeError:", "Binding loop detected", "Cannot assign to")):
                raise RuntimeError("QML error; see " + str(qslog))
        (output / "capture.json").write_text(json.dumps({"resolution": [1920, 1080], "capture": "unretouched grim output; standalone parts use a region of that output", "backdrop": "tests/capture-wallpaper.svg", "quickshell": args.quickshell, "artifacts": str(base)}, indent=2) + "\n")
    finally:
        for process in reversed(processes):
            if process.poll() is None:
                process.terminate()
                try:
                    process.wait(timeout=5)
                except subprocess.TimeoutExpired:
                    process.kill()
                    process.wait()
        for log in logs:
            log.close()


if __name__ == "__main__":
    main()
