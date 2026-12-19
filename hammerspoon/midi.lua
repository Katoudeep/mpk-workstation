-- MIDI detector for MPK Workstation.
--
-- Purpose: discover the MPK Mini and emit only classified automation controls.
-- Dependencies: hs.midi, classifier.lua, constants.lua, utils.lua
-- Inputs: Hammerspoon MIDI callbacks
-- Outputs: classified automation control logs
-- Example: require("midi").start(require("config"))
-- Potential extensions: route classified events to context-aware app logic.

local classifier = require("classifier")
local constants = require("constants")
local utils = require("utils")

local midi = {}

local state = {
  device = nil,
  deviceName = nil,
  isVirtual = false,
}

local function stringContains(value, needle)
  return tostring(value):lower():find(tostring(needle):lower(), 1, true) ~= nil
end

local function findDevice(nameContains)
  local physicalDevices = hs.midi.devices() or {}
  local virtualSources = hs.midi.virtualSources() or {}
  local matchText = nameContains or constants.DEFAULT_DEVICE_NAME_CONTAINS

  for _, deviceName in ipairs(physicalDevices) do
    if stringContains(deviceName, matchText) then
      return deviceName, false, physicalDevices, virtualSources
    end
  end

  for _, deviceName in ipairs(virtualSources) do
    if stringContains(deviceName, matchText) then
      return deviceName, true, physicalDevices, virtualSources
    end
  end

  return nil, false, physicalDevices, virtualSources
end

local function normalizeEvent(deviceName, commandType, metadata)
  local commands = constants.MIDI_COMMANDS

  if commandType == commands.NOTE_ON or commandType == commands.NOTE_OFF then
    local note = metadata.note
    local velocity = metadata.velocity
    local eventType = commandType

    -- Some MIDI devices emit noteOn velocity 0 instead of noteOff.
    if commandType == commands.NOTE_ON and velocity == 0 then
      eventType = commands.NOTE_OFF
    end

    return {
      timestamp = metadata.timestamp or os.date("!%Y-%m-%dT%H:%M:%SZ"),
      deviceName = deviceName,
      type = eventType,
      channel = metadata.channel,
      control = constants.CONTROL_PREFIXES.NOTE .. tostring(note),
      note = note,
      value = velocity,
      velocity = velocity,
      raw = metadata,
    }
  end

  if commandType == commands.CONTROL_CHANGE then
    local controllerNumber = metadata.controllerNumber

    return {
      timestamp = metadata.timestamp or os.date("!%Y-%m-%dT%H:%M:%SZ"),
      deviceName = deviceName,
      type = commandType,
      channel = metadata.channel,
      control = constants.CONTROL_PREFIXES.CC .. tostring(controllerNumber),
      cc = controllerNumber,
      value = metadata.controllerValue,
      raw = metadata,
    }
  end

  return nil
end

local function logAutomationEvent(config, event)
  if config.logToConsole then
    utils.log(
      event.controlType
        .. " "
        .. tostring(event.bank or "")
        .. " "
        .. event.controlId
        .. " value="
        .. tostring(event.rawValue)
        .. " mode="
        .. tostring(event.mode)
    )
  end

  if config.automationLogFile then
    utils.appendJsonLine(config.automationLogFile, event)
  end
end

local function logIgnoredEvent(config, event)
  if config.logIgnoredEvents and event then
    utils.log("Ignoring MIDI event " .. tostring(event.type) .. " " .. tostring(event.control))
  end
end

local function handleMidiEvent(config, onAutomation, onObserved, deviceName, commandType, metadata)
  local event = normalizeEvent(deviceName, commandType, metadata or {})

  if config.logRawMidiEvents and config.rawMidiLogFile and event then
    utils.appendJsonLine(config.rawMidiLogFile, event)
  end

  local automationEvent = event and classifier.classify(config, event)
  if onObserved then onObserved(commandType, metadata or {}, automationEvent) end
  if automationEvent then
    logAutomationEvent(config, automationEvent)
    if onAutomation then onAutomation(automationEvent) end
    return
  end

  logIgnoredEvent(config, event)
end

function midi.start(config, onAutomation, onObserved)
  if not hs or not hs.midi then
    utils.log("hs.midi is unavailable; run this module inside Hammerspoon.")
    return false
  end

  local deviceName, isVirtual, physicalDevices, virtualSources =
    findDevice(config.midiDeviceNameContains)

  if not deviceName then
    utils.log("No MIDI device matching '" .. tostring(config.midiDeviceNameContains) .. "' was found.")
    utils.log("Physical devices: " .. utils.joinList(physicalDevices))
    utils.log("Virtual sources: " .. utils.joinList(virtualSources))
    return false
  end

  local device
  if isVirtual then
    device = hs.midi.newVirtualSource(deviceName)
  else
    device = hs.midi.new(deviceName)
  end

  if not device then
    utils.log("Could not open MIDI device: " .. tostring(deviceName))
    return false
  end

  state.device = device
  state.deviceName = deviceName
  state.isVirtual = isVirtual

  device:callback(function(_, callbackDeviceName, commandType, _, metadata)
    handleMidiEvent(config, onAutomation, onObserved, callbackDeviceName, commandType, metadata)
  end)

  utils.log("Listening for classified pad and knob automation controls from " .. tostring(deviceName))
  return true
end

function midi.stop()
  if state.device then
    state.device:callback(nil)
  end

  state.device = nil
  state.deviceName = nil
  state.isVirtual = false
end

function midi._normalizeEvent(deviceName, commandType, metadata)
  return normalizeEvent(deviceName, commandType, metadata or {})
end

function midi._classifyEvent(config, event)
  return classifier.classify(config, event)
end

return midi
