# Real Imi previews

These ten images are native captures of the actual Imi QML. They are not mockups,
upstream screenshots or composite UI images. PNG captures were converted to
lossless WebP without changing their pixels.

- `subshell/`: complete desktop, dashboard, session screen and fully opened
  settings window at 1920x1080.
- `bar/`: independent vertical bar, horizontal bar and corrected notification.
- `dock/`: independent floating dock, a real Firefox context menu and islands
  design. The menu opens through the pinned application's actual `altAction`.

There is no launcher group because this package has no launcher implementation.
The selected launcher remains a Ryoku setting and Imi routes search to it.

Capture command and isolation details are in [../tests/README.md](../tests/README.md).
The scene uses the generated forest background already used for Python's
isolated previews (`subshells/python/tests/capture-wallpaper.png` in the source
checkout). It is a capture fixture, not a runtime dependency or an installed
wallpaper override. Device/network services are intentionally isolated, so
unknown/disconnected hardware readings are real fixture values.

`capture.json` records the capture processes, file sizes and image hashes.
`screenshots` in item.toml selects the full bundle; shell.barScreenshots and the
dock contribution each select their own images for the Hub/Store preview modal.
