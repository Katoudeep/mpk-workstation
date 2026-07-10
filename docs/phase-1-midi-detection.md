# Phase 1: MIDI Event Detection

## Purpose

Phase 1 proves that Hammerspoon can load MPK Workstation from this repository, detect MPK Mini pad and knob events, normalize them, and write durable discovery logs. It does not perform app routing or actions. Keys are intentionally excluded from the automation surface.

## Setup

Install Lua for syntax validation:

```sh
brew install lua
```

Link the repo-owned Hammerspoon modules into `~/.hammerspoon`:

```sh
scripts/setup-hammerspoon.sh
```

Reload Hammerspoon. The console should show either a listener startup message or a list of available MIDI devices if no MPK-like device is connected.

## Event Schema

Each supported event is written as one JSON object per line in `.local/logs/midi-events.jsonl`.

- `timestamp`: Hammerspoon MIDI timestamp, falling back to UTC.
- `deviceName`: source device name.
- `type`: `noteOn`, `noteOff`, or `controlChange`.
- `channel`: MIDI channel from Hammerspoon metadata.
- `control`: normalized identity, such as `note:36` or `cc:16`.
- `value`: note velocity or CC value.
- `raw`: original Hammerspoon metadata.

`noteOn` events with velocity `0` are normalized to `noteOff` because some MIDI devices encode key release that way.

## Manual Test Checklist

1. Run `scripts/validate-lua.sh`.
2. Run `scripts/setup-hammerspoon.sh`.
3. Reload Hammerspoon.
4. Press MPK pads and turn knobs.
5. Confirm concise console output appears for note and CC events.
6. Confirm `.local/logs/midi-events.jsonl` receives JSONL records.
7. Disconnect the MPK and reload Hammerspoon; the config should report available devices without crashing.
8. Run `scripts/summarize-midi-log.sh` to list unique pad/knob controls observed so far.

## Non-Goals

Phase 1 intentionally excludes keyboard performance, pitch bend, joystick handling, app detection, Logic Pro control, VS Code automation, macOS actions, and future device plugins.
