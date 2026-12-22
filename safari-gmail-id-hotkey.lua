-- Ctrl+Option+Cmd+E: copy a reference to the Gmail conversation open in Safari.
-- Needs Safari Settings > Developer > "Allow JavaScript from Apple Events".
local js = "(function(){var h=Array.from(document.querySelectorAll('h2[data-legacy-thread-id]'))"
  .. ".find(function(e){return e.offsetParent});"
  .. "return h?[h.dataset.legacyThreadId,h.innerText,document.title].join(String.fromCharCode(10)):''})()"

local script = [[
tell application "Safari"
  if (count of documents) is 0 then return ""
  if URL of front document does not start with "https://mail.google.com/" then return ""
  return do JavaScript "]] .. js .. [[" in front document
end tell
]]

local function copyRef()
  local front = hs.application.frontmostApplication()
  if not front or front:bundleID() ~= "com.apple.Safari" then
    return hs.alert.show("Open an email in Safari first")
  end

  local ok, result, err = hs.osascript.applescript(script)
  if not ok then
    print("gmail-ref: " .. hs.inspect(err))
    return hs.alert.show("Couldn't read Safari. Check 'Allow JavaScript from Apple Events' (details in Hammerspoon Console)", 5)
  end

  local id, subject, title = tostring(result or ""):match("^(%x+)\n(.-)\n([^\n]*)$")
  if not id then return hs.alert.show("No open email found") end

  local account
  for found in title:gmatch("[%w._%%+-]+@[%w.-]+%.%a+") do account = found end

  hs.pasteboard.setContents(string.format('Gmail thread %s%s "%s"',
    id, account and (" (" .. account .. ")") or "", subject))
  hs.alert.show("Copied email ref: " .. subject)
end

return hs.hotkey.bind({ "ctrl", "alt", "cmd" }, "e", copyRef)
