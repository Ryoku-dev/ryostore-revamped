# Upstream maintenance

Python tracks Serpantinum `master`, Shima/iris tracks iNiR `main`, and Nomarchy
tracks Omarchy **`quattro`**. Caelestia tracks Caelestia shell `main`, with updates
disabled until its port is repaired and accepted. Nothing installs or switches
the running desktop.

## Automatic update PRs

`upstream-updates.yml` checks daily at 07:23 UTC, or manually for one shell and
base branch. Change its cron expression for weekly checks. Each item has one
rolling `upstream/<id>` draft PR; the bot never merges it automatically.

The workflow reads trusted tools from the base branch and works in a separate
candidate checkout. Existing contributor commits are kept. It merges a newer
base normally, regenerating only generated manifest/registry conflicts. Source
conflicts require review. No reset or force push is used; a remote advance
rejects the push. Existing maintainer PR notes remain outside the generated block.

No upstream installer, executable or test runs in the write-token job. The
publishing step alone receives credentials. An existing ready PR returns to
draft before another update is pushed. Publication refuses to reuse a head
that already has a PR targeting another base branch. Finish or close that PR
before choosing a different base.

PR creation and read-only CI dispatch recover on the next run even when the
source pin has already advanced. A PR-body marker records the commit for which
GitHub accepted the dispatch; it does not claim tests passed. Unchanged runs
preserve ready status and do not dispatch again. If dispatch succeeds but its
marker cannot be saved, retry may dispatch that commit twice.

## Protected three-way updates

Each item has `data/upstream/integration.json`: full commit pin, tracked branch,
explicit upstream-to-local paths, protected adapters, deliberate exclusions and
binding sources. Runtime updates merge pinned upstream, current Ryoku source
and proposed upstream. Ordinary disjoint contributor changes survive.

An overlap, changed local deletion, rename, unmapped new file, protected adapter,
licence/notice change or unreviewed shortcut prevents **all** runtime edits and
pin advancement. The PR carries analysis instead. Static catalogue validation
also rolls back the entire update on failure. No conflict marker is written to
runnable QML. Policy changes must first be reviewed in the base branch.
Generated manifests and the registry share that rollback. Symlinked output
files or parents are refused before updating any runtime file or pin.

Ryoku entrypoints, shared service adapters, settings/palette writers, private
migrations, public IDs, author metadata, notices and licences are protected.
Shima's separately assembled optional runtime keeps its existing
`data/runtime/upstream.json` pin, patches and integrity checks; this tool does
not advance it implicitly.

```sh
python3 -B tools/upstream.py inspect python --out /tmp/python-upstream
python3 -B tools/upstream.py inspect iris --out /tmp/iris-upstream
python3 -B tools/upstream.py inspect nomarchy --out /tmp/nomarchy-upstream
```

Inspection writes reports only to the output directory. Complete git history
avoids compare-API pagination limits. Archive bytes are checked against git blob
IDs and read without extraction; selected symlinks/submodules and oversized files
require review. Diverged upstream history cannot silently replace a pin.

The report records affected components/files, old/new shortcut inventories,
merge blockers, upstream authors and original commit links, plus local
contributor history. `data/upstream/credits.json` retains full commit lists across
batches, including inspected candidates; `acceptedRevision` identifies what was
actually imported. Existing licences, NOTICE and original git authors remain.
Maintenance commits do not add co-authorship trailers.

After resolving a PR, run independent/full/mixed/unload checks, both desktop
design sources and palette modes, new native images for changed UI and current
resource measurements. Clean candidates bump the port patch version and remain
download-paused. Previous images/measurements are historical, never relabelled.

## Shortcut ownership and contribution gates

| Default | Owner | Public command |
| --- | --- | --- |
| Super+W | Ryogami | `ryogami wallpaper ui` |
| Super+V | Ryoku clipboard | `ryoku-shell clipboard` |
| Super+Escape | Ryoku control menu | `ryoku-shell quicksettings` |
| Super+, | Ryoku Hub | `ryoku-shell hub open` |

Follow any user remap in Settings. Never install upstream compositor keymaps.
Window-management defaults stay in Ryoku's provider catalogue. Optional commands
use public services/IPC; custom chords are registered through Ryoku Settings >
Windows > Keyboard shortcuts, preserving user overrides.

Every new shell/bar includes `data/keybindings.json` and generated
`data/KEYBINDINGS.md`; the templates include the four platform actions. Inventory
all upstream definitions and local global-shortcut objects, including dynamic
ones. For every definition, record a working command/remap or explain a deliberate
exclusion. `unported` blocks acceptance; JSON alone is not proof that a command or
registration works. Verify both with native provider tests.

```sh
python3 -B tools/keybindings.py inventory path/to/bindings.lua
python3 -B tools/keybindings.py announce subshells/my-shell
python3 -B tools/keybindings.py check --base origin/main
```

Keep relative source paths, exact digests and definition IDs (`sourceId`). A
changed source needs a refreshed full inventory, disposition review and an
announcement. The bot verifies the digest and inventory, and includes complete
old/new definitions in its report. New/changed local global shortcuts require
the same coverage. Inventories cover Lua calls, KDL chords, QML shortcut objects,
Sway `bindsym`/`bindcode` and Mango `bind` variants. Unresolved variables and
keycodes retain their raw definitions for review rather than guessing a chord.
The initial legacy inventories are audit findings, not claims
that every upstream shortcut was already ported; resolve or justify each before
accepting an update. The draft report makes that work visible.

## Activation and permissions

Scheduled workflows run from the repository default branch. Publish and merge
this workflow/tooling there to activate daily runs. A manual trial can choose the
implementation branch as both workflow ref and base. Under repository Settings >
Actions > General, allow Actions to create pull requests. The maintenance job
uses contents, pull-request and workflow-dispatch write permissions, with no
automatic approval or merge.

The repository token needs no extra secret. Explicit read-only workflow dispatch
avoids depending on PR-event runs that GitHub may hold for approval. See
[GitHub token behavior](https://docs.github.com/en/actions/concepts/security/github_token)
and [repository workflow settings](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-github-actions-settings-for-a-repository).

An organization can supply an optional short-lived App token as
`UPSTREAM_BOT_TOKEN` through its existing secret infrastructure. No account
password or token belongs in git. Permission errors stop publication without
switching accounts or force-pushing.
