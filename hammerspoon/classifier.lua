-- MPK automation control classifier.
--
-- Purpose: fail closed so only confirmed pads and knobs reach automation.
-- Dependencies: constants.lua
-- Inputs: normalized MIDI events from midi.lua
-- Outputs: normalized automation events or nil for ignored performance input
-- Example: classifier.classify(config, event)
-- Potential extensions: per-device profiles and Program selection detection.

local constants = require("constants")

local classifier = {}

local function clamp(value, minimum, maximum)
  if value < minimum then
    return minimum
  end

  if value > maximum then
    return maximum
  end

  return value
end

local function frontmostBundleId()
  if not hs or not hs.application then
    return nil
  end

  local app = hs.application.frontmostApplication()
  if not app then
    return nil
  end

  return app:bundleID()
end

local function padEvent(config, event, bank, controlId)
  return {
    timestamp = event.timestamp,
    deviceName = event.deviceName,
    controlType = "pad",
    bank = bank,
    controlId = controlId,
    rawValue = event.value,
    velocity = event.value,
    mode = config.currentMode,
    frontmostApp = frontmostBundleId(),
    raw = event.raw,
  }
end

local function knobEvent(config, event, controlId, cc)
  local rawValue = clamp(tonumber(event.value) or 0, 0, 127)

  return {
    timestamp = event.timestamp,
    deviceName = event.deviceName,
    controlType = "knob",
    controlId = controlId,
    cc = cc,
    rawValue = rawValue,
    normalizedValue = rawValue / 127,
    mode = config.currentMode,
    frontmostApp = frontmostBundleId(),
    raw = event.raw,
  }
end

function classifier.classify(config, event)
  local profile = constants.MPK_MINI

  if event.type == constants.MIDI_COMMANDS.NOTE_ON then
    local padId = profile.BANK_A_PAD_NOTES[event.note]
    if padId then
      return padEvent(config, event, "A", padId)
    end
  end

  if event.type == constants.MIDI_COMMANDS.NOTE_OFF then
    local padId = profile.BANK_B_PAD_NOTES[event.note]
    if padId then
      return padEvent(config, event, "B", padId)
    end
  end

  if event.type == constants.MIDI_COMMANDS.CONTROL_CHANGE then
    local knobId = profile.KNOB_BY_CC[event.cc]
    if knobId then
      return knobEvent(config, event, knobId, event.cc)
    end
  end

  return nil
end

function classifier._clamp(value, minimum, maximum)
  return clamp(value, minimum, maximum)
end

return classifier

