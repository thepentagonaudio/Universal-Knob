# TPAM Universal Knob v0.4.3 Manual

## Requirements

- REAPER
- ReaImGui 0.10 or later

## Install and first run

1. In REAPER, open **Actions > Show action list**.
2. Choose **New action > Load ReaScript** and select `TPAM - Universal Knob v0.4.3.lua`. The source file can be outside REAPER's `Scripts` folder.
3. Run **TPAM - Universal Knob v0.4.3** from the Action List.

On first run, the script copies itself to REAPER's `Scripts` folder, overwriting an existing copy with the same filename. It enables the `__startup.lua` hook and adds the installed copy to the Action List. If loaded from another location, the original Action List entry is removed; earlier v0.4.x entries are also removed. Startup can later be disabled in Settings.

## Using the knob

- Drag vertically to change the value.
- Hold **Ctrl** while dragging for fine adjustment (10 times finer than normal).
- Hold **Shift** while dragging for extra-fine adjustment (10 times finer than Ctrl, 100 times finer than normal). Shift takes precedence if both modifiers are held.
- Modifier changes affect subsequent pointer movement without jumping the value.
- Use the mouse wheel for incremental adjustment.
- Double-click the knob to restore the value captured in Settings.
- Right-click the window background to open Settings.

## Settings tabs

### Target

Select **Monitoring FX**, **Master Bus**, or a project track, then choose the target type:

- **Plugin parameter**: choose a plugin and parameter. **Open Plugin** or **Close Plugin** shows the selected plugin's floating GUI and reflects whether it is open. **Auto open plugin when selected** controls whether choosing a plugin opens its GUI automatically.
- **Track volume / pan**: control the selected track's volume or pan.
- **Send / hardware output**: choose a send or hardware output and control its volume or pan.
- **Disconnected**: leave the knob without a target.

**Capture Current Value** stores the current target value for double-click restore. **Reset This Knob** disconnects the target and restores the knob defaults.

### Appearance

- **Window Name** sets the knob window title on the next launch.
- **Accent Color** sets the knob's arc color; choose a custom color or restore the original.
- **Background Brightness** adjusts the knob window background.

### Behavior

- **Show tooltips** enables or disables setting descriptions. It is on by default. Keep the pointer stationary over a control for at least one second to show its tooltip.
- **Auto open plugin when selected** opens a plugin GUI when selecting it from the plugin list.
- **Run on REAPER startup** adds or removes the script's startup hook.

### Manage

- **Add Another Knob** creates another independently configured knob.
- **Terminate This Knob** closes and removes this knob and its saved settings.
- **FULL RESET SCRIPT** removes all knobs, saved settings, and the startup hook.
- **UNINSTALL** removes the installed script and Action List entry, startup hook, and saved settings.

## Multiple instances

The script prevents creating multiple active instances of the same installed copy and displays a notice if it is already running. REAPER may show its own ReaScript task-control prompt before the script can display that notice.
