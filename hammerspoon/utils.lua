-- Utility helpers for MPK Workstation.
--
-- Purpose: centralize filesystem, encoding, and safe logging helpers.
-- Dependencies: Hammerspoon hs.json when running inside Hammerspoon
-- Inputs: Lua tables and filesystem paths
-- Outputs: console messages and JSONL log lines
-- Example: utils.appendJsonLine(path, event)
-- Potential extensions: log rotation and structured diagnostics.

local utils = {}

function utils.log(message)
  print("[MPK Workstation] " .. tostring(message))
end

function utils.shellQuote(value)
  return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

function utils.dirname(path)
  return tostring(path):match("^(.*)/[^/]*$") or "."
end

function utils.ensureDirectory(path)
  local command = "mkdir -p " .. utils.shellQuote(path)
  local ok, reason, code = os.execute(command)
  return ok == true or ok == 0, reason, code
end

local function jsonEncode(value)
  if hs and hs.json and hs.json.encode then
    return hs.json.encode(value)
  end

  error("hs.json.encode is required when writing MIDI event logs")
end

function utils.appendJsonLine(path, value)
  local directory = utils.dirname(path)
  local ok, reason, code = utils.ensureDirectory(directory)
  if not ok then
    utils.log("Could not create log directory " .. directory .. ": " .. tostring(reason or code))
    return false
  end

  local file, errorMessage = io.open(path, "a")
  if not file then
    utils.log("Could not open log file " .. path .. ": " .. tostring(errorMessage))
    return false
  end

  local encoded = jsonEncode(value)
  file:write(encoded)
  file:write("\n")
  file:close()
  return true
end

function utils.joinList(values)
  if not values or #values == 0 then
    return "(none)"
  end

  return table.concat(values, ", ")
end

return utils

