-- Menu-bar editor for MPK MIDI shortcuts.
-- Dependencies: Hammerspoon 1.x and shortcut_dashboard.html beside this file.
-- Inputs: dashboard messages and classified MPK events.
-- Outputs: saved hs.settings mappings and macOS keystrokes.
-- Example: midi.start(config, dashboard.onMidi)
-- Extension: add action types in dispatch and expose them in the editor.

local dashboard = {}
local settingsKey = "mpk-workstation.shortcut-dashboard"
local profiles = hs.settings.get(settingsKey .. ".profiles") or {
  developer = hs.settings.get(settingsKey) or {},
}
local selection = hs.settings.get(settingsKey .. ".selection") or "auto"
local activeProfile
local automaticProfile = "casual"
local bindings = {}
local applicationProfiles = {
  ["com.apple.logic10"] = "audio",
  ["com.apple.mobilelogic"] = "audio",
  ["com.microsoft.VSCode"] = "developer",
  ["com.microsoft.VSCodeInsiders"] = "developer",
  ["com.apple.Terminal"] = "developer",
  ["com.googlecode.iterm2"] = "developer",
}
local validProfiles = {developer = true, audio = true, casual = true}
local defaults = {
  developer = {
    ["mpk:A:PAD_1"] = {"Start debugging", "f5", "vscode", "Start the selected debug configuration or continue after a pause."},
    ["mpk:A:PAD_2"] = {"Stop debugging", "shift+f5", "vscode", "End the active debug session."},
    ["mpk:A:PAD_3"] = {"Toggle breakpoint", "f9", "vscode", "Set or remove a breakpoint on the current line."},
    ["mpk:A:PAD_4"] = {"Integrated terminal", "ctrl+`", "vscode", "Show or hide the terminal without leaving the editor."},
    ["mpk:A:PAD_5"] = {"Quick Open", "cmd+p", "vscode", "Type part of a file name to jump straight to it."},
    ["mpk:A:PAD_6"] = {"Command Palette", "cmd+shift+p", "vscode", "Find and run a VS Code command by name."},
    ["mpk:A:PAD_7"] = {"Source Control", "ctrl+shift+g", "vscode", "Review changes and stage files in the current repository."},
    ["mpk:A:PAD_8"] = {"Problems", "cmd+shift+m", "vscode", "Review errors and warnings in the workspace."},
    ["mpk:B:PAD_1"] = {"Save All", "cmd+alt+s", "vscode", "Save all open files before testing or switching tasks."},
    ["mpk:B:PAD_2"] = {"Format Document", "alt+shift+f", "vscode", "Apply the active formatter to the current file."},
    ["mpk:B:PAD_3"] = {"Rename Symbol", "f2", "vscode", "Rename a symbol and update references supported by the language service."},
    ["mpk:B:PAD_4"] = {"Find References", "shift+f12", "vscode", "See where the symbol under the cursor is used."},
    ["mpk:B:PAD_5"] = {"Go to Definition", "f12", "vscode", "Jump to the declaration of the symbol under the cursor."},
    ["mpk:B:PAD_6"] = {"Previous Editor", "ctrl+shift+tab", "vscode", "Return to a recently used editor."},
    ["mpk:B:PAD_7"] = {"Next Editor", "ctrl+tab", "vscode", "Move forward through the editor switcher."},
    ["mpk:B:PAD_8"] = {"Close Editor", "cmd+w", "vscode", "Close the current editor tab."},
    ["mpk:K1:ccw"] = {"Scroll up", "ctrl+pageup", "vscode", "Scroll toward earlier lines without moving the cursor."},
    ["mpk:K1:cw"] = {"Scroll down", "ctrl+pagedown", "vscode", "Scroll toward later lines without moving the cursor."},
  },
  audio = {},
  casual = {
    ["mpk:A:PAD_1"] = {"Open ChatGPT", "open:chatgpt", nil, "Focus the ChatGPT desktop app."},
    ["mpk:A:PAD_2"] = {"Open Spotify", "open:spotify", nil, "Focus Spotify to browse music and playlists."},
    ["mpk:A:PAD_3"] = {"Open browser", "open:browser", nil, "Focus Chrome when it is running, or open Safari."},
    ["mpk:A:PAD_4"] = {"Open Notes", "open:notes", nil, "Focus Apple Notes to capture an idea."},
    ["mpk:A:PAD_5"] = {"Open YouTube", "open:youtube", nil, "Open YouTube in your default browser."},
    ["mpk:A:PAD_6"] = {"Play / Pause", "media:play", nil, "Toggle playback for the active macOS media session."},
    ["mpk:A:PAD_7"] = {"Previous track", "media:previous", nil, "Send the previous-track command to the active media session."},
    ["mpk:A:PAD_8"] = {"Next track", "media:next", nil, "Send the next-track command to the active media session."},
    ["mpk:B:PAD_1"] = {"Browser address bar", "cmd+l", "browser", "Search or enter an address in Safari or Chrome."},
    ["mpk:B:PAD_2"] = {"New tab", "cmd+t", "browser", "Open a fresh tab in Safari or Chrome."},
    ["mpk:B:PAD_3"] = {"Reopen closed tab", "cmd+shift+t", "browser", "Recover the last tab you closed."},
    ["mpk:B:PAD_4"] = {"Find on page", "cmd+f", "browser", "Find text on the current webpage."},
    ["mpk:B:PAD_5"] = {"New note", "cmd+n", "notes", "Create a note while Notes is focused."},
    ["mpk:B:PAD_6"] = {"Search all notes", "cmd+alt+f", "notes", "Find an existing note while Notes is focused."},
    ["mpk:B:PAD_7"] = {"Spotify search", "cmd+k", "spotify", "Search for a track, artist, or playlist in Spotify."},
    ["mpk:B:PAD_8"] = {"Toggle mute", "media:mute", nil, "Mute or unmute the current Mac audio output."},
    ["mpk:K1:ccw"] = {"Volume down", "media:volume-down", nil, "Lower Mac output volume in steps."},
    ["mpk:K1:cw"] = {"Volume up", "media:volume-up", nil, "Raise Mac output volume in steps."},
    ["mpk:K2:ccw"] = {"Page up", "pageup", nil, "Move up a page in the focused view."},
    ["mpk:K2:cw"] = {"Page down", "pagedown", nil, "Move down a page in the focused view."},
    ["mpk:K3:ccw"] = {"Previous tab", "browser:previous-tab", nil, "Move to the tab on the left in Safari or Chrome."},
    ["mpk:K3:cw"] = {"Next tab", "browser:next-tab", nil, "Move to the tab on the right in Safari or Chrome."},
  },
}
local deviceConnected = false
local testing = false
local lastPreview = {}
local window, menu, controller
local modifiers = {"ctrl", "alt", "shift", "cmd", "fn"}
local event = hs.eventtap.event
local mediaKeys = {
  ["media:play"] = "PLAY", ["media:previous"] = "PREVIOUS", ["media:next"] = "NEXT",
  ["media:mute"] = "MUTE", ["media:volume-down"] = "SOUND_DOWN", ["media:volume-up"] = "SOUND_UP",
}
local launchApps = {
  ["open:chatgpt"] = "com.openai.codex", ["open:spotify"] = "com.spotify.client",
  ["open:notes"] = "com.apple.Notes",
}
local browserIds = {["com.apple.Safari"] = true, ["com.google.Chrome"] = true}
local browserTabs = {
  ["browser:previous-tab"] = {["com.apple.Safari"] = "ctrl+shift+tab", ["com.google.Chrome"] = "cmd+alt+left"},
  ["browser:next-tab"] = {["com.apple.Safari"] = "ctrl+tab", ["com.google.Chrome"] = "cmd+alt+right"},
}
local repeatInterval = {knob = 0.15, pad = 0.08}
local lastDispatch = {}
local lastKnobValue = {}

local function validId(id)
  if type(id) ~= "string" then return false end
  return id:match("^mpk:[AB]:PAD_[1-8]$") or id:match("^mpk:K[1-8]$")
    or id:match("^mpk:K[1-8]:cw$") or id:match("^mpk:K[1-8]:ccw$")
end

local function defaultFor(id)
  return defaults[activeProfile][id]
end

local function effectiveBinding(id)
  local binding = bindings[id]
  if binding and (binding.output or binding.disabled) then return binding end
  local base = id:match("^(mpk:K[1-8]):cc?w$")
  if base and binding == nil and bindings[base] then return bindings[base] end
  if base and binding then return binding end
  local preset = defaultFor(id)
  if not preset then return binding end
  return {label = preset[1], output = preset[2], scope = preset[3]}
end

local function publish(message)
  if not window then return end
  local visibleBindings = {}
  local visiblePresets = {}
  for id in pairs(bindings) do
    if validId(id) then visibleBindings[id] = effectiveBinding(id) end
  end
  for id, preset in pairs(defaults[activeProfile]) do
    visibleBindings[id] = effectiveBinding(id)
    visiblePresets[id] = {label = preset[1], shortcut = preset[2], scope = preset[3], description = preset[4]}
  end
  local payload = hs.json.encode({
    bindings = visibleBindings, presets = visiblePresets,
    connected = deviceConnected, message = message or "",
    selection = selection, profile = activeProfile, testing = testing,
  })
  window:evaluateJavaScript("window.updateDashboard(" .. payload .. ")")
end

local function previewInput(id, detail)
  if not testing or not window then return end
  local now = hs.timer.absoluteTime() / 1e9
  local key = id or "unmapped"
  if now - (lastPreview[key] or -math.huge) < 0.05 then return end
  lastPreview[key] = now
  local payload = hs.json.encode({id = id, detail = detail})
  window:evaluateJavaScript("window.previewControllerInput?.(" .. payload .. ")")
end

local function refreshProfile(app)
  app = app or hs.application.frontmostApplication()
  local bundleId = app and app:bundleID()
  -- Opening the editor should keep the profile of the app it was opened from.
  if bundleId and bundleId ~= "org.hammerspoon.Hammerspoon" then
    automaticProfile = applicationProfiles[bundleId] or "casual"
  end
  local profile = selection == "auto" and automaticProfile or selection
  if activeProfile == profile then return end
  activeProfile = profile
  bindings = profiles[profile] or {}
  lastDispatch = {}
  lastKnobValue = {}
  publish()
end

local function chord(flags, key)
  local parts = {}
  for _, modifier in ipairs(modifiers) do
    if flags[modifier] then parts[#parts + 1] = modifier end
  end
  parts[#parts + 1] = key
  return table.concat(parts, "+")
end

local function save(id, binding)
  local nextBindings = {}
  for key, value in pairs(bindings) do nextBindings[key] = value end
  nextBindings[id] = binding
  profiles[activeProfile] = nextBindings
  hs.settings.set(settingsKey .. ".profiles", profiles)
  bindings = nextBindings
end

local function dispatch(binding)
  if not binding or not binding.output then return false end
  local output = binding.output
  if binding.scope or browserTabs[output] then
    local app = hs.application.frontmostApplication()
    local id = app and app:bundleID()
    if binding.scope == "vscode" and id ~= "com.microsoft.VSCode"
        and id ~= "com.microsoft.VSCodeInsiders" then return false end
    if binding.scope == "browser" and not browserIds[id] then return false end
    if binding.scope == "notes" and id ~= "com.apple.Notes" then return false end
    if binding.scope == "spotify" and id ~= "com.spotify.client" then return false end
    if browserTabs[output] then
      output = browserTabs[output][id]
      if not output then return false end
    end
  end
  if launchApps[output] then
    return hs.application.launchOrFocusByBundleID(launchApps[output])
  end
  if output == "open:browser" then
    local browser = hs.application.get("com.google.Chrome") and "com.google.Chrome" or "com.apple.Safari"
    return hs.application.launchOrFocusByBundleID(browser)
  end
  if output == "open:youtube" then
    hs.urlevent.openURL("https://www.youtube.com/")
    return true
  end
  if mediaKeys[output] then
    for _, down in ipairs({true, false}) do
      event.newSystemKeyEvent(mediaKeys[output], down):post()
    end
    return true
  end
  local parts = {}
  for part in output:gmatch("[^+]+") do parts[#parts + 1] = part end
  local key = table.remove(parts)
  for _, down in ipairs({true, false}) do
    event.newKeyEvent(parts, key, down):post()
  end
  return true
end

local function parseOutput(output)
  if type(output) ~= "string" then return nil end
  output = output:lower():gsub("%s+", "")
  if output == "" or mediaKeys[output] or browserTabs[output] or launchApps[output]
      or output == "open:browser" or output == "open:youtube" then return output end
  local flags, key = {}, nil
  local allowed = {cmd=true, shift=true, alt=true, ctrl=true, fn=true}
  for part in (output .. "+"):gmatch("(.-)%+") do
    if key then return nil end
    if allowed[part] and not flags[part] then
      flags[part] = true
    elseif hs.keycodes.map[part] and not allowed[part] then
      key = part
    else
      return nil
    end
  end
  return key and chord(flags, key)
end

function dashboard.onObservedMidi(commandType, metadata, classified)
  if not testing or not window then return end
  -- Releases from a recognized pad should leave its last result on screen.
  local profile = require("constants").MPK_MINI
  local note = metadata.note
  if not classified and note and
      ((commandType == "noteOff" and profile.BANK_A_PAD_NOTES[note])
        or (commandType == "noteOn" and profile.BANK_B_PAD_NOTES[note])) then
    return
  end
  local detail = commandType .. " · channel " .. tostring(metadata.channel or "?")
  if note then
    detail = detail .. " · note " .. note .. " · velocity " .. tostring(metadata.velocity)
  elseif metadata.controllerNumber then
    detail = detail .. " · CC " .. metadata.controllerNumber .. " · value " .. tostring(metadata.controllerValue)
  end
  local payload = hs.json.encode({detail = detail, matched = classified ~= nil})
  window:evaluateJavaScript("window.previewRawMidi?.(" .. payload .. ")")
end

function dashboard.onMidi(input)
  refreshProfile()
  local id = input.bank and ("mpk:" .. input.bank .. ":" .. input.controlId)
    or ("mpk:" .. input.controlId)
  if not validId(id) then return end
  if input.controlType == "knob" then
    local value = input.normalizedValue
    if type(value) ~= "number" then return end
    local previous = lastKnobValue[id]
    lastKnobValue[id] = value
    -- Absolute MIDI values need a baseline before they establish direction.
    if previous == nil or previous == value then
      if previous == nil then previewInput(id, "CC " .. input.cc .. " · " .. input.rawValue) end
      return
    end
    id = id .. (value > previous and ":cw" or ":ccw")
  end
  if testing then
    local detail = input.controlType == "knob"
      and ("CC " .. input.cc .. " · " .. input.rawValue)
      or ("Bank " .. input.bank .. " · velocity " .. input.velocity)
    previewInput(id, detail)
    return
  end
  if activeProfile == "audio" then return end
  local binding = effectiveBinding(id)
  if not binding or not binding.output then return end
  if input.controlType == "knob" and binding.output:match("^open:") then return end
  local interval = repeatInterval[input.controlType]
  if not interval then return end
  local now = hs.timer.absoluteTime() / 1e9
  if now - (lastDispatch[id] or -math.huge) < interval then return end
  if dispatch(binding) then lastDispatch[id] = now end
end

function dashboard.setConnected(connected)
  deviceConnected = connected
  lastKnobValue = {}
  lastDispatch = {}
  publish()
end

local function handleMessage(message)
  local data = message.body
  if type(data) ~= "table" then return end
  if data.action == "test" then
    testing = data.enabled == true
    lastPreview = {}
    publish()
    return
  end
  if data.action == "profile" then
    if data.selection ~= "auto" and not validProfiles[data.selection] then return end
    selection = data.selection
    hs.settings.set(settingsKey .. ".selection", selection)
    refreshProfile()
    publish()
    return
  end
  if data.action == "ready" then publish() return end
  if not validId(data.id) then return end
  if activeProfile == "audio" then return end
  if data.action == "save" then
    local output = parseOutput(data.output)
    if not output then publish("Enter a shortcut such as cmd+shift+p or f8.") return end
    if data.id:match("^mpk:K") and output:match("^open:") then
      publish("Assign app launches to pads.")
      return
    end
    local preset = defaultFor(data.id)
    local scope = preset and output == preset[2] and preset[3] or nil
    save(data.id, {output = output ~= "" and output or nil, disabled = output == "", scope = scope})
    publish("Shortcut saved.")
  elseif data.action == "clear" then
    save(data.id, {disabled = true})
    publish("Mapping cleared.")
  elseif data.action == "reset" then
    save(data.id, nil)
    publish("Default restored.")
  end
end

function dashboard.show()
  refreshProfile()
  if window then window:show():bringToFront(true) return end
  local directory = require("config").repoRoot .. "/hammerspoon"
  local file = io.open(directory .. "/shortcut_dashboard.html", "r")
  if not file then hs.alert.show("Shortcut dashboard HTML is missing.") return end
  local html = file:read("*a")
  file:close()
  local screen = hs.screen.mainScreen():frame()
  local width, height = math.min(980, screen.w - 40), math.min(720, screen.h - 40)
  controller = hs.webview.usercontent.new("shortcuts"):setCallback(handleMessage)
  window = hs.webview.new({
    x = screen.x + (screen.w - width) / 2, y = screen.y + (screen.h - height) / 2,
    w = width, h = height,
  }, {}, controller):windowStyle({"titled", "closable", "resizable"})
    :windowTitle("Controller Shortcuts"):allowTextEntry(true)
    :deleteOnClose(true):windowCallback(function(action)
      if action == "closing" then
        testing = false
        window = nil
      end
    end)
  window:html(html):show():bringToFront(true)
end

menu = hs.menubar.new()
menu:setTitle("Shortcuts")
menu:setMenu({{title = "Controller Dashboard…", fn = dashboard.show}})

refreshProfile()
dashboard.appWatcher = hs.application.watcher.new(function(_, action, app)
  if action == hs.application.watcher.activated then refreshProfile(app) end
end):start()

return dashboard
