-- Start the MPK detector, reconnect it when MIDI devices change, and route
-- classified controls to the menu-bar shortcut dashboard.
local config = require("config")
local midi = require("midi")
local dashboard = require("shortcut_dashboard")

hs.urlevent.bind("mpk-workstation", dashboard.show)

local function connectMidi()
  midi.stop()
  dashboard.setConnected(midi.start(config, dashboard.onMidi, dashboard.onObservedMidi))
end

connectMidi()
hs.midi.deviceCallback(connectMidi)
