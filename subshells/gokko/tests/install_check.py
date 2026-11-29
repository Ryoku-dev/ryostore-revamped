"""Exercise Gokko's real Store package in a private home and local catalogue."""
import argparse
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--ryostore", type=Path, required=True)
parser.add_argument("--ryoku-root", type=Path, required=True)
args = parser.parse_args()
item = Path(__file__).resolve().parents[1]
store = item.parents[1]
base = Path(tempfile.mkdtemp(prefix="gokko-install-"))
catalogue = base / "catalogue"
(catalogue / "subshells").mkdir(parents=True)
shutil.copytree(item, catalogue / "subshells/gokko")
registry = json.loads((store / "subshells/registry.json").read_text())
registry["subshells"] = [row for row in registry["subshells"] if row["id"] == "gokko"]
registry_path = catalogue / "subshells/registry.json"
registry_path.write_text(json.dumps(registry))
home = base / "home"
home.mkdir()
runtime = base / "run"
runtime.mkdir(mode=0o700)
env = os.environ.copy()
for key in list(env):
    if key.startswith(("RYOKU_", "RYOSTORE_", "QS_")):
        env.pop(key)
env.update(
    HOME=str(home), XDG_CONFIG_HOME=str(home / ".config"),
    XDG_STATE_HOME=str(home / ".local/state"), XDG_DATA_HOME=str(home / ".local/share"),
    XDG_CACHE_HOME=str(home / ".cache"), XDG_RUNTIME_DIR=str(runtime),
    RYOSTORE_REVAMPED_BASE=str(catalogue), RYOSTORE_BASE=str(catalogue),
    RYOSTORE_SHIPPED_ROOT=str(args.ryoku_root.resolve() / "ryoku/shell/quickshell/shell"),
)
step = 0


def run(*command, success=True):
    global step
    step += 1
    result = subprocess.run([str(args.ryostore.resolve()), *command], env=env,
                            text=True, capture_output=True, timeout=40)
    (base / f"{step:02d}.log").write_text(result.stdout + result.stderr)
    if success and result.returncode:
        raise RuntimeError(result.stdout + result.stderr)
    return result


print("Artifacts:", base, flush=True)
paused = run("install", "subshells", "gokko", success=False)
assert paused.returncode and "paused" in (paused.stdout + paused.stderr).lower()
# Unpause only this private catalogue copy so the candidate can be installed.
registry["subshells"][0]["downloadPaused"] = False
registry["subshells"][0].pop("downloadPauseReason", None)
registry_path.write_text(json.dumps(registry))
run("install", "subshells", "gokko")
config = home / ".config/ryoku"
config.mkdir(parents=True, exist_ok=True)
shell = config / "shell.json"
launcher = config / "launcher.json"
shell.write_text(json.dumps({"barStyle": "orpheus", "dock": {"design": "ryoku", "enabled": True}, "unrelated": 42}))
launcher.write_text(json.dumps({"variant": "", "hiddenApps": ["preserved.desktop"]}))
index_path = home / ".local/state/ryoku/store/shells.json"


def record():
    return next(row for row in json.loads(index_path.read_text())["items"] if row["id"] == "gokko")


run("internal", "shells-sync")
assert not record()["inUse"] and not record()["prepared"]
launcher.write_text(json.dumps({"variant": "gokko-spotlight", "hiddenApps": ["preserved.desktop"]}))
run("internal", "shells-sync")
entry = record()
assert entry["inUse"] and entry["prepared"]
assert entry["subshellEntry"] != entry["entry"]
assert Path(entry["subshellEntry"]).is_file() and Path(entry["entry"]).is_file()
unpacked = Path(entry["dir"])
assert (unpacked / "bin/gokko-icons.py").is_file()
payload = base / "payload"
shutil.copytree(unpacked, payload)
run("internal", "shells-apply", "gokko")
state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
assert state["subshell"] == "gokko" and state["barStyle"] == "gokko"
assert state["dock"]["design"] == "gokko-dock" and state["unrelated"] == 42
assert launch["variant"] == "gokko-spotlight" and launch["hiddenApps"] == ["preserved.desktop"]
state["barStyle"] = "orpheus"
shell.write_text(json.dumps(state))
run("internal", "shells-sync")
assert record()["inUse"] and "widgets" in json.loads(index_path.read_text())["activeOwns"]
run("remove", "subshells", "gokko")
state, launch = json.loads(shell.read_text()), json.loads(launcher.read_text())
assert state["subshell"] == "" and state["barStyle"] == "orpheus"
assert state["dock"]["design"] == "ryoku" and state["unrelated"] == 42
assert launch["variant"] == "" and launch["hiddenApps"] == ["preserved.desktop"]
assert not unpacked.exists()
assert not (home / ".local/state/ryoku/store/qml/gokko").exists()
result = {"pausedInstallRejected": True, "packedWhileInactive": True,
          "launcherOnlyPrepared": True, "fullPresetApplied": True,
          "mixedBarKeepsWidgets": True, "removalPreservesOtherChoices": True,
          "payloadRoot": str(payload)}
(base / "result.json").write_text(json.dumps(result, indent=2) + "\n")
print("PASS: install, packing, preset, mixing and removal; payload:", payload)
