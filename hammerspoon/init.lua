-- MPK Workstation Hammerspoon entrypoint.
--
-- Purpose: keep startup small and delegate behavior to durable modules.
-- Dependencies: config.lua, midi.lua
-- Inputs: Hammerspoon reload/startup lifecycle
-- Outputs: MIDI detector startup and console status
-- Example: symlink this directory into ~/.hammerspoon, then reload Hammerspoon.
-- Potential extensions: add router startup once Phase 2 exists.

local config = require("config")
local midi = require("midi")

midi.start(config)

