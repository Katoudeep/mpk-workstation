-- Shared constants for MPK Workstation.
--
-- Purpose: avoid magic strings and numbers across modules.
-- Dependencies: none
-- Inputs: stable MIDI and application identifiers
-- Outputs: constants table
-- Example: constants.MIDI_COMMANDS.NOTE_ON
-- Potential extensions: bundle IDs, action names, and device profiles.

local constants = {}

constants.MIDI_COMMANDS = {
  NOTE_ON = "noteOn",
  NOTE_OFF = "noteOff",
  CONTROL_CHANGE = "controlChange",
}

constants.MODES = {
  CREATE = "create",
  DRUMS = "drums",
  RECORD = "record",
  MIX = "mix",
  DEVELOP = "develop",
  DESK = "desk",
  COMMUNICATE = "communicate",
  PLAY = "play",
}

constants.CONTROL_PREFIXES = {
  NOTE = "note:",
  CC = "cc:",
}

constants.DEFAULT_DEVICE_NAME_CONTAINS = "MPK"

constants.MPK_MINI = {
  -- Confirmed from live MPKmini2/Hammerspoon testing. Bank A and Bank B use
  -- different MIDI event types, so event type is part of the allowlist.
  BANK_A_PAD_NOTES = {
    [48] = "PAD_1",
    [49] = "PAD_2",
    [50] = "PAD_3",
    [51] = "PAD_4",
    [44] = "PAD_5",
    [45] = "PAD_6",
    [46] = "PAD_7",
    [47] = "PAD_8",
  },
  BANK_B_PAD_NOTES = {
    [32] = "PAD_1",
    [33] = "PAD_2",
    [34] = "PAD_3",
    [35] = "PAD_4",
    [36] = "PAD_5",
    [37] = "PAD_6",
    [38] = "PAD_7",
    [39] = "PAD_8",
  },
  KNOB_BY_CC = {
    [1] = "K1",
    [2] = "K2",
    [3] = "K3",
    [4] = "K4",
    [5] = "K5",
    [6] = "K6",
    [7] = "K7",
    [8] = "K8",
  },
}

return constants
