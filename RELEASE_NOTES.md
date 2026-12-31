# Release Notes

## v0.4.3 — 2026-12-31

### Highlights

- Organized Settings into Target, Appearance, Behavior, and Manage tabs.
- Added Shift+drag extra-fine control and prevented value jumps when switching drag modifiers.
- Made the plugin GUI button reflect and toggle the selected plugin's open state.
- Improved tooltip sizing and settings-window layout, including bottom-anchored credits.
- Clarified the plugin auto-open setting label.
- Updated first-run installation to migrate v0.4.2 and earlier v0.4.x Action List entries.

### Documentation

- [Universal Knob v0.4.3 manual](MANUAL.md)

### Download

- [Universal Knob v0.4.3.lua](TPAM%20-%20Universal%20Knob%20v0.4.3.lua)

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
- [Universal Knob v0.3.1 Manual](TPAM%20-%20Universal%20Knob%20v0.3.1%20-%20Manual.pdf)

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
