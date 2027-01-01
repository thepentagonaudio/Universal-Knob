# TPAM Universal Knob
## User Manual | Version 0.4.5

## 1 Overview

TPAM Universal Knob is a compact, theme-aware controller for REAPER. It adjusts plugin parameters, track volume and pan, sends and hardware-output levels from independent floating or docked windows.

Universal Knob began as a practical way to adjust listening level independently of the mix, inspired by the monitoring workflows in Cubase Control Room or Harrison Mixbus monitor sections. It also works as a general-purpose parameter controller. Each knob has its own target, appearance and saved position.

### Monitoring and rendering

For an independent listening-level control, assign the knob to the gain or volume parameter of a plugin in REAPER's Monitoring FX chain, or to a suitably routed hardware output. Avoid using the Master Bus volume for this purpose: changing the master level changes the mix output and affects rendered output files.

## 2 Installation

### 2.1 Install ReaPack

- If **Extensions > ReaPack** is already available, proceed to 2.2.
- Download `ReaPack.ReaperPkg` from https://reapack.com/ for REAPER 7.86 or newer.
- Open **Actions > Show action list**, search for **File: Import configuration/package...**, select it and click **Run**.
- Choose the downloaded package and restart REAPER.
- On older REAPER versions, place the appropriate ReaPack binary in the resource path's `UserPlugins` directory and restart.

### 2.2 Install ReaImGui

- Open **Extensions > ReaPack > Browse packages**.
- Search for **ReaImGui: ReaScript binding for Dear ImGui**, right-click and choose **Install**.
- Click **Apply** and restart REAPER.

### 2.3 Install Universal Knob

- Save `TPAM - Universal Knob v0.4.5.lua` together with the `knob_skins` folder.
- Open **Actions > Show action list**, choose **New action > Load ReaScript**, and select the Lua file. The source file can be outside REAPER's `Scripts` folder.
- Run the action.

On first start, the script copies or overwrites itself in `Scripts/TPAM - Universal Knob` and installs the bundled skins in its `knob_skins` subfolder. It then enables the `__startup.lua` hook and registers the installed script in the Action List. If loaded from another location, the original Action List entry and earlier v0.4.x entries are removed, along with known earlier root-level script and skin files.

If no knob appears, the window reads **Right-click the window and open Settings**. Assign a target to display the knob.

## 3 Assigning a knob

Right-click the window background to open Settings. Select a **Track / Bus** and a **Target**, then choose the appropriate plugin parameter, volume/pan control, send or hardware output. A valid target reveals the rotary control.

- **Track / Bus:** Monitoring FX, Master Bus or a project track.
- **Target:** Disconnected, Plugin parameter, Track volume / pan, or Send / hardware output.
- **Plugin parameter:** choose an FX and one of its parameters.
- **Track / send:** select Volume or Pan. For sends, first choose the relevant send or hardware output.

The Settings window is divided into these tabs:

- **Target** — target selection, plugin controls and value capture/reset actions.
- **Appearance** — window name, accent color and background brightness.
- **Behavior** — plugin auto-open, startup and tooltip options.
- **Manage** — add/terminate knobs and full-reset/uninstall actions.

## 4 Independent monitor-volume control

To adjust listening volume without changing the Master Bus fader, choose one of the following configurations. Verify routing before adjusting loudspeaker levels.

### Option A — Plugin in Monitoring FX

- Open **View > Monitoring FX** and insert a gain or volume-control plugin.
- In Universal Knob Settings, choose **Track / Bus: Monitoring FX**.
- Choose **Target: Plugin parameter**, then select the plugin and its gain or volume parameter.
- Close Settings and adjust the knob. Monitoring FX processing remains separate from the normal mix render.

### Option B — Hardware output volume

- Configure a hardware output send to the intended monitor speaker outputs on the master track or a dedicated monitoring bus.
- In Universal Knob Settings, select the **Track / Bus** that owns that hardware output.
- Choose **Target: Send / hardware output**, select the correct hardware output and choose **Volume**.
- Check that the knob changes only the intended listening output.

### Routing note

Selecting Monitoring FX exposes monitoring plugin parameters; it does not create a hardware output send. For Option B, choose the actual track or bus that owns the hardware send.

## 5 Controls overview

- Vertical drag: adjust value.
- Ctrl + drag: fine adjustment (10 times finer than normal).
- Shift + drag: extra-fine adjustment (10 times finer than Ctrl, 100 times finer than normal). Shift takes precedence if both Ctrl and Shift are held.
- Mouse wheel: incremental adjustment.
- Double-click: restore the value captured in Settings.
- Right-click the knob while it controls a plugin parameter: toggle that plugin's floating GUI.
- Right-click the knob while it controls track volume/pan or a send/hardware output: show that track's routing and I/O window.
- Right-click the window background: open Settings.

Modifier changes do not jump the knob value; they affect subsequent pointer movement while dragging.

## 6 Settings and multiple knobs

### Target tab

- **Capture Current Value:** set the double-click restore value.
- **Reset This Knob:** disconnect the target and restore the default accent.
- **GUI:** open or close the selected plugin GUI.
- **Routing:** show the selected track's routing and I/O window. Click outside the window to close it; right-clicking the knob does the same.
- **Auto open plugin when selected:** open the plugin GUI automatically when selecting a plugin.
- Saved sends and hardware outputs are matched by their routing identity, so reordering them does not normally change the knob's target. On upgrade, older settings are initialized from their saved index; verify the selected target once. If a target is removed or its identity becomes ambiguous, select it again.

### Appearance tab

- **Window Name:** rename the knob; the name applies on next launch.
- **Hardware Style:** choose **Classic**, **Studio Black**, **Brushed Aluminum**, or **Vintage Cream**. The hardware skins use bundled images; Classic keeps the original drawn appearance.
- **Accent Color:** customize the knob colour.
- **Background Brightness:** adjust the theme-derived background.

### Behavior tab

- **Show tooltips:** enable or disable setting descriptions. Tooltips are enabled by default and appear after the pointer remains stationary over a setting for at least one second.
- **Run on REAPER startup:** add or remove the startup hook.

### Manage tab

- **Add Another Knob:** create an independent controller, open its Settings page, and position it near the current knob.
- **Terminate This Knob:** remove the selected knob.
- **FULL RESET SCRIPT:** clear saved knobs and settings after confirmation.
- **UNINSTALL:** full reset, remove the startup hook and Action List entries, delete the installed script and skin files and their folders, and clear saved settings.

If another instance is already running, the script displays a notice and stops instead of opening a duplicate. REAPER may show its own ReaScript task-control prompt before the script can display that notice.

## 7 Windows and startup

Each knob can float or dock, with window geometry saved for later sessions. The Settings window uses a fixed 620 px height across tabs and reopenings, sized to fit the plugin-parameter Target layout; credits remain fixed at the bottom.

Enable **Run on REAPER startup** to add a hook to `__startup.lua`; untick it to remove the hook. Back up any existing startup customizations.

## 8 References and credits

- ReaPack: https://reapack.com/user-guide
- ReaImGui: https://codeberg.org/cfillion/reaimgui

Fernando Matias | The Pentagon Audio Manufacturers

Vibe coded with AI assistance. Always use AI for good :)

## 9 MIT License

Copyright (c) 2026 Fernando Matias

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

The MIT License applies to TPAM - Universal Knob and its accompanying documentation.

## 10 Release notes

### Version 0.4.5 | 2027-01-01

- Installed the script and skins under `Scripts/TPAM - Universal Knob`, with the images in its `knob_skins` subfolder.
- Migrated known earlier root-level script and skin files into the new installation layout.
- Updated uninstall to remove the installed script, bundled skin files and their folders.
- Aligned all credits lines and added the build date in `Jan-01-2027` format.

### Version 0.4.4 | 2027-01-01

- Added per-knob image-based Studio Black, Brushed Aluminum and Vintage Cream hardware styles, with Classic retained as the default.
- Smoothed hardware image textures and toned down rim grooves to reduce aliasing when resized.
- Kept hardware faces uncluttered at small sizes by removing the added scale ticks.
- Bundled original, generic hardware artwork and updated installation/uninstall to manage its image assets.

### Version 0.4.3 | 2026-12-31

- Organized Settings into Target, Appearance, Behavior and Manage tabs.
- Added Shift+drag extra-fine control and prevented value jumps when switching drag modifiers.
- Added Open/Close Plugin behavior that reflects the selected plugin GUI state.
- Added delayed setting tooltips and a Show tooltips toggle.
- Improved settings-window layout and bottom-anchored credits.
- Updated first-run installation to migrate earlier v0.4.x Action List entries.
