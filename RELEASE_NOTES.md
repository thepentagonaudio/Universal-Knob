# Release Notes

## Unreleased

### Highlights

- Right-click a knob controlling a plugin parameter to toggle that plugin's floating GUI.
- Use the **Routing** button in Settings or right-click the knob to show the selected track's routing window; clicking outside closes it.
- Resolve saved sends by routing identity rather than list position, and require reselection if the original send is missing or ambiguous.
- Fix the Settings window at 250 × 600 px across tabs.

## v0.4.5 — 2027-01-01

### Highlights

- Installed the script and skins under `Scripts/TPAM - Universal Knob`, with the images in its `knob_skins` subfolder.
- Migrated known earlier root-level script and skin files into the new installation layout.
- Updated uninstall to remove the installed script, bundled skin files and their folders.
- Aligned all credits lines and added the build date in `Jan-01-2027` format.
- Fixed an ImGui window-stack error when docked knob windows are moved.
- Made **Add Another Knob** open the new controller's Settings page and position it near the current knob.

### Download

- [Bundled installation package](https://github.com/thepentagonaudio/Universal-Knob/releases/download/v0.4.5/TPAM-Universal-Knob-v0.4.5.zip)
- [Universal Knob v0.4.5.lua](TPAM%20-%20Universal%20Knob%20v0.4.5.lua)
- [Universal Knob v0.4.5 manual](MANUAL.md)

## v0.4.4 — 2027-01-01

### Highlights

- Added per-knob image-based Studio Black, Brushed Aluminum and Vintage Cream hardware styles, with Classic retained as the default.
- Smoothed hardware image textures and toned down rim grooves to reduce aliasing when resized.
- Kept hardware faces uncluttered at small sizes by removing the added scale ticks.
- Bundled original, generic hardware artwork and updated installation/uninstall to manage its image assets.

### Download

- [Universal Knob v0.4.4.lua](TPAM%20-%20Universal%20Knob%20v0.4.4.lua)
- [Universal Knob v0.4.4 manual](MANUAL.md)

## v0.4.3 — 2026-12-31

### Highlights

- Organized Settings into Target, Appearance, Behavior, and Manage tabs.
- Added Shift+drag extra-fine control and prevented value jumps when switching drag modifiers.
- Made the plugin GUI button reflect and toggle the selected plugin's open state.
- Improved tooltip sizing and settings-window layout, including bottom-anchored credits.
- Clarified the plugin auto-open setting label.
- Updated first-run installation to migrate v0.4.2 and earlier v0.4.x Action List entries.

### Download

- [Universal Knob v0.4.3.lua](TPAM%20-%20Universal%20Knob%20v0.4.3.lua)
- [Universal Knob v0.4.3 manual](MANUAL.md)

## v0.4.2 — 2026-12-31

### Highlights

- Improved tooltip sizing so descriptions wrap within a readable, wider tooltip.
- Reorganized Settings controls for a more natural workflow.
- Made the selected-plugin GUI button toggle between opening and closing the floating window.
- Updated first-run installation to migrate v0.4 and v0.4.1 entries to v0.4.2.

### Downloads

- [Universal Knob v0.4.2.lua](TPAM%20-%20Universal%20Knob%20v0.4.2.lua)

## v0.4.1 — 2026-12-31

### Highlights

- Added setting descriptions as delayed tooltips, enabled by default with a toggle in Settings.
- Improved tooltip readability with a consistent, wider text wrap.
- Updated first-run installation to migrate v0.4 installations to the v0.4.1 script.

### Downloads

- [Universal Knob v0.4.1.lua](TPAM%20-%20Universal%20Knob%20v0.4.1.lua)

## v0.4 — 2026-12-31

### Highlights

- Added a per-knob setting to open a plugin's floating GUI when selected from the plugin dropdown.
- Added an **Open Plugin** button to open the selected plugin GUI on demand.
- Prevented duplicate instances from opening and added an already-running notice.
- Retained the existing v0.3.1 settings and saved-knob compatibility.
- Fixed uninstall to remove the Action List entry for both the loaded script and its installed copy.
- Enabled first-run startup installation by default, replacing any existing `Scripts` copy and moving the Action List entry to that installed copy.

### Downloads

- [Universal Knob v0.4.lua](TPAM%20-%20Universal%20Knob%20v0.4.lua)

## v0.3.1 — 2026-12-30

### Highlights

- Removed right-click numeric entry from the knob because plugin parameter formats vary and did not produce consistent results.
- Kept right-clicking the window background as the way to open Settings.
- Removed the unused value parser and stale interaction cache fields.

### Downloads

- [Universal Knob v0.3.1.lua](TPAM%20-%20Universal%20Knob%20v0.3.1.lua)

## v0.3 — 2026-12-30

### Highlights

- Added theme-aware knob rendering that follows the active REAPER theme.
- Added support for controlling FX parameters, track volume and pan, and sends.
- Added customizable knob names, accents, brightness, and reset values.
- Added startup installation and uninstall controls.
- Added persistent window positions and saved knob configuration.
- Improved rendering performance by precomputing knob arc points.
- Fixed ImGui window handling to ensure hidden windows are closed correctly.
- Updated the README and manual for v0.3 installation and usage.
