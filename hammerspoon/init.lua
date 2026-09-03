require("hs.ipc")

local hotkeyModifiers = { "ctrl", "alt", "cmd" }

local function frontmostWindowOn(screen)
  for _, window in ipairs(hs.window.orderedWindows()) do
    if window:isStandard() and window:screen():id() == screen:id() then
      return window
    end
  end
end

local function centerOf(frame)
  return { x = frame.x + frame.w / 2, y = frame.y + frame.h / 2 }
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
