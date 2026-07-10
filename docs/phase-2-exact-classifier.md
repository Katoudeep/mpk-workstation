# Phase 2: Exact Pad/Knob Classifier

## Purpose

Phase 2 makes the MIDI layer fail closed. Hammerspoon may observe MPK MIDI events, but only exact confirmed pad and knob combinations become workstation automation events.

Piano keys, joystick, octave controls, arpeggiator controls, Full Level, Note Repeat, Program Change, and Program Select are ignored by automation.

## Confirmed Controls

Bank A pads use `noteOn`:

| Pad | Note |
| --- | --- |
| PAD_1 | 48 |
| PAD_2 | 49 |
| PAD_3 | 50 |
| PAD_4 | 51 |
| PAD_5 | 44 |
| PAD_6 | 45 |
| PAD_7 | 46 |
| PAD_8 | 47 |

Bank B pads use `noteOff`:

| Pad | Note |
| --- | --- |
| PAD_1 | 32 |
| PAD_2 | 33 |
| PAD_3 | 34 |
| PAD_4 | 35 |
| PAD_5 | 36 |
| PAD_6 | 37 |
| PAD_7 | 38 |
| PAD_8 | 39 |

Knobs use `controlChange`:

| Knob | CC |
| --- | --- |
| K1 | 1 |
| K2 | 2 |
| K3 | 3 |
| K4 | 4 |
| K5 | 5 |
| K6 | 6 |
| K7 | 7 |
| K8 | 8 |

## Event Logs

Classified automation events are written to `.local/logs/automation-events.jsonl`.

Raw MIDI discovery logging is disabled by default. Set `config.logRawMidiEvents = true` in `hammerspoon/config.lua` when capturing new mappings.

## Safety Notes

Ignored events are not errors. They are expected for piano keys and performance controls.

Program 2 Drums pads remain unsafe for automation until Logic Pro pad pass-through is verified. If Hammerspoon observation prevents Logic from receiving pad notes, Drums mode should use knobs only.

