# MPK Workstation

## Open From the Dock

Click **MPK Workstation** in the Dock or open `~/Applications/MPK Workstation.app`
in Finder. The launcher opens the controller dashboard in Hammerspoon. After
installing or updating the Hammerspoon modules, choose **Reload Config** once
to register the launcher. **Shortcuts → Controller Dashboard** in the menu bar
opens the same window.

For a fresh installation on this workstation, run
`sh scripts/install-launchers.sh` from the repository root. It expects the
sibling `cover-tools` checkout with its virtual environment installed and
creates both launcher apps in `~/Applications`. Drag either app into the Dock
to pin it. The launchers use the logos from their dashboards.

## Controller Dashboard

In Auto, Casual is the default for everyday apps. Bank A opens ChatGPT, Spotify, the browser, Notes, and YouTube, then offers play/pause and track controls. Bank B covers browser navigation, Notes, Spotify search, and mute. K1 adjusts system volume, K2 pages up and down, and K3 changes browser tabs. K4–K8 are available for custom mappings.

Knobs accept any starting MIDI value from 0–127. The first reading establishes a baseline, and subsequent changes trigger the assigned turn direction. Saved overrides take precedence over the Casual template. Use **Restore default** on an individual control to adopt its new assignment.

Each profile includes starter shortcuts. Select a control and use **Save shortcut** to override it, **Clear mapping** to disable it, or **Restore default** to bring back the template value. Built-in VS Code shortcuts check the frontmost app before dispatch.

The **Profile** menu supports automatic switching and manual overrides. In **Auto**, Logic Pro selects Audio Engineer, VS Code and Terminal/iTerm2 select Developer, and other apps select Casual User. The dashboard edits the active profile and opening it keeps the last active app's profile. Previous assignments appear in Developer. Audio Engineer pauses MPK shortcut dispatch so Logic can handle the controller directly.

Run `scripts/setup-hammerspoon.sh` from the repository root after adding the dashboard, then choose **Reload Config** in Hammerspoon. Open **Shortcuts → Controller Dashboard** from the macOS menu bar.

- **Akai MPK mini:** Choose Bank A or B and select a pad, or select a clockwise or counterclockwise slot for K1–K8. Enter a shortcut such as `cmd+shift+p` and select **Save shortcut**. Knobs repeat at a limited rate as their MIDI value changes. The first value after connecting establishes direction for the next value. Existing knob shortcuts apply to both directions until you change or clear a direction.

Mappings are saved in Hammerspoon settings and send shortcuts to the focused app. Use **Clear mapping** to remove an assignment. Hammerspoon needs macOS Accessibility access to send shortcuts.

MPK Workstation is a macOS automation framework centered on the Akai MPK Mini MK3. The controller is treated as a pad-and-knob control surface; piano keys and performance controls are not part of the automation surface.

## Prerequisites

- macOS with Hammerspoon installed and granted Accessibility permissions.
- Akai MPK Mini MK3 connected and visible to CoreMIDI.
- Homebrew Lua for local syntax checks:

```sh
brew install lua
```

## Setup

From the repository root, link the Hammerspoon modules into `~/.hammerspoon`:

```sh
scripts/setup-hammerspoon.sh
```

The script refuses to replace non-symlink files, so existing handwritten Hammerspoon files are not overwritten silently.

## Validate

Run Lua and shell syntax checks before reloading Hammerspoon:

```sh
scripts/validate-lua.sh
sh -n scripts/setup-hammerspoon.sh
```

## Use Current Classifier

1. Open Hammerspoon.
2. Reload config from the Hammerspoon menu.
3. Open the Hammerspoon Console.
4. Press MPK Bank A/B pads and turn knobs.
5. Confirm console messages for classified `pad` and `knob` automation controls.
6. Review structured JSONL events in `.local/logs/automation-events.jsonl`.

Summarize the controls seen so far:

```sh
scripts/summarize-midi-log.sh
```

If no MPK-like device is found, Hammerspoon logs available physical and virtual MIDI devices instead of crashing. Ignored piano-key and performance-control events are expected and are not errors.

## Troubleshooting

If the console says `Can't find ~/.hammerspoon/init.lua`, run:

```sh
scripts/setup-hammerspoon.sh
ls -la ~/.hammerspoon/init.lua
```

Then reload Hammerspoon. The setup script creates `~/.hammerspoon/init.lua` as a symlink to `hammerspoon/init.lua` in this repository. A console message from before setup may remain visible until the next reload.

## Current Scope

The current implementation supports exact pad and knob classification only. Keyboard performance, pitch bend, joystick handling, app routing, Logic Pro control, VS Code automation, macOS actions, and plugin support are intentionally deferred.

See [docs/phase-1-midi-detection.md](/Users/jaime/Developer/mpk-workstation/docs/phase-1-midi-detection.md) for the event schema and manual test checklist.
See [docs/phase-2-exact-classifier.md](/Users/jaime/Developer/mpk-workstation/docs/phase-2-exact-classifier.md) for the current pad/knob classifier.
See [docs/control-mapping.md](/Users/jaime/Developer/mpk-workstation/docs/control-mapping.md) for the pad/knob mapping workflow.
