# Upstream maintenance and shortcut ownership

The owner requested daily/weekly upstream update PRs for Python, Shima (iris),
Nomarchy and, once repaired, Caelestia. Local Ryoku features and contributor
changes must survive. Every PR must explain affected components, shortcuts,
conflicts, provenance and contributor credit. Updates never merge themselves.

## Approach

A blind upstream copy would discard the port. A subtree would not match the
existing independently split layouts. Use explicit source-to-port maps and a
three-way merge: pinned upstream, current Ryoku source, proposed upstream.
This is an implementation choice based on the existing port organization.

One rolling branch/PR per shell avoids daily duplicates. Existing PR branches
are advanced normally, never reset or force-pushed; contributor commits on them
are preserved. A changed integration policy or conflicting base branch requires
manual review. No upstream executable, install script or test runs in the
write-token job. Read-only CI is dispatched explicitly for proposed branches.

## Contracts

- Daily checks, manual dispatch, one PR per item, no automatic merge.
- Each item has `data/upstream/integration.json`: full revision, repository,
  tracked branch, explicit mappings and protected local adapters. New unmapped
  upstream files, rename/delete conflicts and guarded changes are announced.
- A conflict or policy failure is transactional: no partially updated runtime
  files and no advanced pin. A draft PR carries the report and proposed diff.
- Caelestia starts disabled with a repair reason; the tool refuses applying it.
- Notices/licences, platform adapters, local entrypoints, public IDs, migration
  scripts, appearance/palette bindings and ownership metadata are protected.
- Successful candidates bump the port patch version, regenerate manifests and
  remain download-paused. Old measurements and images are never relabelled.
- Public author names, original commit SHAs/URLs/subjects and local contributor
  commits are recorded. No co-authorship/attribution trailer is added to commits.
- `Super+W` routes to `ryogami wallpaper ui`; `Super+V` to
  `ryoku-shell clipboard`; `Super+Escape` to `ryoku-shell quicksettings`;
  `Super+,` to `ryoku-shell hub open`. The core window-manager binding catalogue
  remains the default owner; packages never install compositor configurations.
- A keybinding ledger accounts for upstream bindings and their ported action,
  remap or explicit exclusion. New/changed binding sources require renewed
  review, with an announcement in the PR. Unsupported actions are blockers,
  never silently described as ported. New templates include this contract.

## Delivery

Implement tooling, workflow and contributor documentation locally and prove the
merge/publishing behavior with temporary git repositories and mocked GitHub.
Exercise real upstream inspection without applying or installing a new shell.
Scheduled runs begin only after the workflow reaches the repository default
branch and Actions has permission to create PRs. Optional GitHub App credentials
can remove GitHub's workflow-approval friction; the repository token works by
dispatching read-only CI explicitly. No account secret is required locally.
