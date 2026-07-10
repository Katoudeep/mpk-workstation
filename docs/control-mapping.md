# MPK Control Mapping

## Purpose

This project treats the MPK Mini as a pad-and-knob control surface. Keys are intentionally excluded from workstation automation because some keys are unreliable and because the long-term goal is contextual control, not keyboard performance.

## Capture Workflow

1. Reload Hammerspoon.
2. Press each pad once, in a consistent order.
3. Turn each knob enough to generate values.
4. Summarize detected controls:

```sh
scripts/summarize-midi-log.sh
```

The script reads `.local/logs/midi-events.jsonl` and prints unique normalized controls such as `note:36` and `cc:4`.

## Confirmed Mapping Table

This mapping is specific to the current MPKmini2 configuration observed through Hammerspoon.

| Physical Control | MIDI Control | Notes |
| --- | --- | --- |
| Bank A Pad 1 | `noteOn note:48` |  |
| Bank A Pad 2 | `noteOn note:49` |  |
| Bank A Pad 3 | `noteOn note:50` |  |
| Bank A Pad 4 | `noteOn note:51` |  |
| Bank A Pad 5 | `noteOn note:44` |  |
| Bank A Pad 6 | `noteOn note:45` |  |
| Bank A Pad 7 | `noteOn note:46` |  |
| Bank A Pad 8 | `noteOn note:47` |  |
| Bank B Pad 1 | `noteOff note:32` | Controller-specific bank behavior |
| Bank B Pad 2 | `noteOff note:33` | Controller-specific bank behavior |
| Bank B Pad 3 | `noteOff note:34` | Controller-specific bank behavior |
| Bank B Pad 4 | `noteOff note:35` | Controller-specific bank behavior |
| Bank B Pad 5 | `noteOff note:36` | Controller-specific bank behavior |
| Bank B Pad 6 | `noteOff note:37` | Controller-specific bank behavior |
| Bank B Pad 7 | `noteOff note:38` | Controller-specific bank behavior |
| Bank B Pad 8 | `noteOff note:39` | Controller-specific bank behavior |
| Knob 1 | `controlChange cc:1` |  |
| Knob 2 | `controlChange cc:2` |  |
| Knob 3 | `controlChange cc:3` |  |
| Knob 4 | `controlChange cc:4` |  |
| Knob 5 | `controlChange cc:5` |  |
| Knob 6 | `controlChange cc:6` |  |
| Knob 7 | `controlChange cc:7` |  |
| Knob 8 | `controlChange cc:8` |  |

## Routing Rule

Future app mappings should reference physical controls by stable names, such as `pad_1` or `knob_1`, after this map is confirmed. They should not bind directly to raw MIDI numbers in application modules.
