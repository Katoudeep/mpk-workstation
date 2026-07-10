# MPK Workstation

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
