-- User-tunable MPK Workstation settings.
--
-- Purpose: keep local preferences out of device and routing modules.
-- Dependencies: none
-- Inputs: edited constants such as device match text and log paths
-- Outputs: configuration table consumed by runtime modules
-- Example: set midiDeviceNameContains = "MPK mini" to target one controller.
-- Potential extensions: per-application profiles and multiple input devices.

local config = {}

config.repoRoot = "/Users/jaime/Developer/mpk-workstation"
config.midiDeviceNameContains = "MPK"
config.currentMode = "develop"
config.logIgnoredEvents = false
config.logToConsole = true
config.logRawMidiEvents = false
config.rawMidiLogFile = config.repoRoot .. "/.local/logs/midi-events.jsonl"
config.automationLogFile = config.repoRoot .. "/.local/logs/automation-events.jsonl"

return config
