# Upstream Maintenance Implementation Plan

> Implement inline using the executing-plans and verification skills. The owner
> explicitly asked to start work; routine implementation choices are recorded
> in the design rather than introducing another approval round.

**Goal:** prepare protected, credited upstream PRs and enforce shortcut porting.

**Architecture:** Python standard-library tooling reads pinned upstream trees,
three-way merges explicit mappings, produces deterministic reports and advances
rolling PR branches without force pushes. GitHub Actions schedules trusted
tooling and dispatches read-only candidate checks. Caelestia stays disabled.

**Tech stack:** Python 3.11+, git, GitHub Actions/REST, JSON, existing catalogue.

**Spec:** ../specs/2026-11-29-upstream-maintenance-design.md

## Files and interfaces

- `tools/ryostore_tools/upstream/`: model/config validation, git source access,
  merge planning, reports/credits and GitHub publication, one concern per file.
- `tools/upstream.py`: inspect/prepare/publish/check CLI.
- `tools/ryostore_tools/keybindings.py`: reserved routes and ledger validation.
- `subshells/{python,iris,nomarchy,caelestia}/data/upstream/integration.json`:
  full pins, mapped/protected source paths and enable gates.
- Item `data/keybindings.json`: public binding port/review ledger.
- `tests/test_upstream*.py`, `tests/test_keybindings.py`: meaningful offline
  history, conflict, attribution, publication and policy regression coverage.
- `.github/workflows/upstream-updates.yml`: daily/manual rolling PR workflow.
- Existing catalogue CI, templates, contributing and maintenance docs: checks,
  announcements, enabling and recovery instructions.

## Review focus

1. Conflicting edits/deletions must preserve every current local byte.
2. A moving or rewritten upstream branch must not silently discard history.
3. Contributor commits on a rolling PR branch must survive subsequent runs.
4. New shortcuts and protected-route collisions must block acceptance.
5. The write-token job must not execute proposed upstream code or overwrite
   notices, workflow files, platform state or local adapter files.

## Tasks

- [x] Write/run failing merge, ownership, credit and shortcut policy tests.
- [x] Implement source fetching, mapped three-way planning and transactionality.
- [x] Add four explicit source maps and binding inventories; keep Caelestia gated.
- [x] Implement rolling PR publication and daily workflow with read-only CI.
- [x] Integrate contributor validation, announcements and documentation.
- [x] Verify offline end-to-end histories, real inspect-only updates, all Store
  tests, generation, original measurement gates and whitespace. Record limits.

## Verification and review

- `python3 -B -m unittest discover -s tests -p 'test_*.py' -v`: 143 pass.
- `python3 -B tools/test.py`: 16 items pass; optional pinned native/runtime and
  resource probes retain their documented skips.
- `python3 -B tools/build.py`: passes. `--check` reports exactly the existing
  13 historical measurement-version gaps, without stale generated files.
- Final live inspection: Python 514 commits/964 paths, iris 1292/2434,
  Nomarchy 1837/5428. Every pin stays unchanged; legacy shortcut debt, protected
  adapters and source conflicts require review. Caelestia refuses updates.
- A fresh read-only review found generated-output symlinks, missing Sway/Mango
  inventories, cross-base head reuse and publication recovery defects. Each
  has a failing-then-passing regression. Generation now shares rollback with
  source/pin changes; publication recovery preserves ready PRs on no-op runs.
- Python AST and workflow YAML structure checks pass. No desktop QML, service,
  compositor, live configuration or historical resource record was changed.

The workflow is prepared on the feature branch. Daily execution starts only
after default-branch integration and repository permission to create PRs.
No upstream candidate runtime has been imported or accepted by this work.
