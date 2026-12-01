require("hs.ipc")

local hotkeyModifiers = { "ctrl", "alt", "cmd" }

local function centerOf(frame)
  return { x = frame.x + frame.w / 2, y = frame.y + frame.h / 2 }
end

local function frontmostWindowOn(screen)
  for _, window in ipairs(hs.window.orderedWindows()) do
    if window:isStandard() and window:screen():id() == screen:id() then
      return window
    end
  end
end

local function focusScreen(pickNeighbour)
  return function()
    local focused = hs.window.focusedWindow()
    local current = focused and focused:screen() or hs.mouse.getCurrentScreen()
    if not current then return end

    local target = pickNeighbour(current)
    if not target or target:id() == current:id() then return end

    local window = frontmostWindowOn(target)
    if window then
      window:application():activate()
      window:focus()
    end

    hs.mouse.absolutePosition(centerOf(window and window:frame() or target:frame()))
  end
end

hs.hotkey.bind(hotkeyModifiers, "right", focusScreen(function(screen) return screen:next() end))
hs.hotkey.bind(hotkeyModifiers, "left", focusScreen(function(screen) return screen:previous() end))

local function isWordStart(text, index)
  if index == 1 then return true end

  local previous = text:sub(index - 1, index - 1)
  if not previous:match("%w") then return true end

  return text:sub(index, index):match("%u") ~= nil and previous:match("%l") ~= nil
end

local function termScore(term, field)
  local lowered = field:lower()
  local best, from = nil, 1

  while true do
    local first, last = lowered:find(term, from, true)
    if not first then return best end

    local startsWord = isWordStart(field, first)
    local endsWord = last == #field or not field:sub(last + 1, last + 1):match("%w")
    local score = 10
      + (startsWord and 20 or 0)
      + ((startsWord and endsWord) and 20 or 0)
      + (first == 1 and 10 or 0)

    best = math.max(best or score, score)
    from = first + 1
  end
end

local function matchScore(query, fields)
  local total, length = 0, 0
  for _, field in ipairs(fields) do
    length = length + #field.text
  end

  for term in query:lower():gmatch("%S+") do
    local best
    for _, field in ipairs(fields) do
      local score = termScore(term, field.text)
      if score then best = math.max(best or 0, score * field.weight) end
    end
    if not best then return nil end
    total = total + best
  end

  return total * 1000 - math.min(length, 999)
end

local switcherFilter = hs.window.filter.new(nil)
local switcherWindows = {}
local switcherChoices = {}

local function windowChoices(skippedApps)
  local choices = {}
  switcherWindows = {}

  for _, window in ipairs(switcherFilter:getWindows(hs.window.filter.sortByFocusedLast)) do
    local application = window:application()
    local appName = application and application:name() or "Unknown"

    if not skippedApps[appName] then
      local title = window:title()
      local screen = window:screen()

      switcherWindows[window:id()] = window
      choices[#choices + 1] = {
        text = (title and title ~= "") and title or appName,
        subText = appName .. (screen and (" · " .. screen:name()) or ""),
        windowId = window:id(),
      }
    end
  end

  return choices
end

local safariTabListing = [[
tell application "Safari"
  set listing to {}
  repeat with theWindow in windows
    try
      set windowId to id of theWindow as text
      repeat with tabIndex from 1 to count of tabs of theWindow
        set end of listing to windowId & "|" & (tabIndex as text) & "|" & (name of tab tabIndex of theWindow)
      end repeat
    end try
  end repeat
  set AppleScript's text item delimiters to linefeed
  return listing as text
end tell
]]

local function safariTabChoices()
  if not hs.application.get("Safari") then return {} end

  local ok, listing = hs.osascript.applescript(safariTabListing)
  if not ok or type(listing) ~= "string" then return {} end

  local choices = {}
  for line in listing:gmatch("[^\n]+") do
    local windowId, tabIndex, title = line:match("^(%d+)|(%d+)|(.*)$")
    if windowId then
      choices[#choices + 1] = {
        text = title ~= "" and title or "Untitled tab",
        subText = "Safari · tab " .. tabIndex,
        safariWindow = tonumber(windowId),
        safariTab = tonumber(tabIndex),
      }
    end
  end

  return choices
end

local function collectChoices()
  local tabs = safariTabChoices()
  local choices = windowChoices(#tabs > 0 and { Safari = true } or {})

  for _, tab in ipairs(tabs) do
    choices[#choices + 1] = tab
  end

  return choices
end

local function focusWindowChoice(choice)
  local window = switcherWindows[choice.windowId]
  if not window then return end

  if window:isMinimized() then window:unminimize() end

  local application = window:application()
  if application then application:activate() end
  window:focus()

  local frame = window:frame()
  if frame then hs.mouse.absolutePosition(centerOf(frame)) end
end

local function focusSafariChoice(choice)
  hs.osascript.applescript(string.format([[
tell application "Safari"
  set targetWindow to window id %d
  set current tab of targetWindow to tab %d of targetWindow
  set index of targetWindow to 1
  activate
end tell
]], choice.safariWindow, choice.safariTab))
end

local switcher = hs.chooser.new(function(choice)
  if not choice then return end

  if choice.windowId then
    focusWindowChoice(choice)
  else
    focusSafariChoice(choice)
  end
end)

switcher:rows(12)
switcher:placeholderText("Switch to a window or Safari tab")

switcher:queryChangedCallback(function(query)
  if query == "" then
    switcher:choices(switcherChoices)
    return
  end

  local ranked = {}
  for _, choice in ipairs(switcherChoices) do
    local score = matchScore(query, {
      { text = choice.text, weight = 2 },
      { text = choice.subText, weight = 1 },
    })
    if score then
      ranked[#ranked + 1] = { score = score, order = #ranked, choice = choice }
    end
  end

  table.sort(ranked, function(a, b)
    if a.score ~= b.score then return a.score > b.score end
    return a.order < b.order
  end)

  local matches = {}
  for _, entry in ipairs(ranked) do
    matches[#matches + 1] = entry.choice
  end

  switcher:choices(matches)
end)

hs.hotkey.bind(hotkeyModifiers, "space", function()
  if switcher:isVisible() then
    switcher:hide()
    return
  end

  switcherChoices = collectChoices()
  switcher:choices(switcherChoices)
  switcher:query(nil)
  switcher:show()
end)

local trackedConfigDir = hs.fs.pathToAbsolute(hs.configdir .. "/init.lua"):match("^(.*)/[^/]*$")

hs.pathwatcher.new(trackedConfigDir, function(files)
  for _, file in ipairs(files) do
    if file:sub(-4) == ".lua" then
      hs.reload()
      return
    end
  end
end):start()

if hs.accessibilityState() then
  hs.alert.show("Hammerspoon config loaded")
else
  hs.alert.show("Hammerspoon needs Accessibility permission", 5)
  hs.accessibilityState(true)
end
