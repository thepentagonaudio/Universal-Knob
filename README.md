# TPAM Universal Knob v0.4.5

A compact, theme-aware controller for REAPER. Use it to adjust listening level independently of the mix or control FX parameters, track volume and pan, and sends.

## Requirements

- REAPER
- ReaImGui 0.10 or later

## Controls

- Drag vertically to adjust the value; hold **Ctrl** while dragging for fine adjustment or **Shift** for extra-fine adjustment.
- Use the mouse wheel for incremental adjustment.
- Double-click to restore the value captured in Settings.
- In Settings, enable **Auto open plugin when selected** to open a plugin's floating GUI whenever you select it from the plugin dropdown. The option is saved per knob.
- Use **GUI** in Settings or right-click the knob to toggle the selected plugin GUI. Use **Routing** in Settings or right-click the knob to show the selected track's routing window; click outside it to close.
- Settings tooltips are on by default; keep the pointer still over a setting for one second to see its description. Toggle **Show tooltips** to turn them off.
- Settings are organized into **Target**, **Appearance**, **Behavior**, and **Manage** tabs.
- In **Manage**, **Add Another Knob** creates a separate controller, opens its Settings page, and positions it near the current knob.
- Appearance includes image-based **Studio Black**, **Brushed Aluminum**, and **Vintage Cream** hardware styles, plus the original **Classic** drawing.
- The Settings window expands to fit the tallest Target layout (plugin parameters), then keeps that height across tabs and reopenings; credits stay anchored at the bottom.
- Running the script again while an instance is open displays a notice instead of opening a duplicate.
- Right-click the window background to open Settings.

## Install

1. Keep the `knob_skins` folder beside the Lua file. In REAPER, open **Actions > Show action list**, click **New action > Load ReaScript**, and select the Lua file. It can be outside REAPER's `Scripts` folder.
2. Run **TPAM - Universal Knob v0.4.5** from the Action List. On first run, it installs the script in `Scripts/TPAM - Universal Knob` and the skins in its `knob_skins` subfolder, enables the `__startup.lua` hook, and registers the installed script in the Action List. It also removes earlier v0.4.x root-level script and skin files. You can later disable startup in Settings.

For setup, controls, startup behavior, and uninstall instructions, see the [Universal Knob v0.4.5 manual](MANUAL.md).

## Release history

See [RELEASE_NOTES.md](RELEASE_NOTES.md) for the version history and release downloads.
