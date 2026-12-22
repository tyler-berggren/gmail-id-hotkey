-- Ctrl+Option+Cmd+E: copy a reference to the Gmail conversation open in Safari or Chrome.
-- The browser must allow JavaScript from Apple Events (see README).
local js = "(function(){var h=Array.from(document.querySelectorAll('h2[data-legacy-thread-id]'))"
  .. ".find(function(e){return e.offsetParent});"
  .. "return h?[h.dataset.legacyThreadId,h.innerText,document.title].join(String.fromCharCode(10)):''})()"

local browsers = {
  ["com.apple.Safari"] = {
    app = "Safari",
    page = "front document",
    count = "documents",
    run = 'do JavaScript "' .. js .. '" in front document',
    setting = "Safari > Settings > Developer > Allow JavaScript from Apple Events",
  },
  ["com.google.Chrome"] = {
    app = "Google Chrome",
    page = "active tab of front window",
    count = "windows",
    run = 'execute active tab of front window javascript "' .. js .. '"',
    setting = "Chrome > View > Developer > Allow JavaScript from Apple Events",
  },
}

local M = {}

-- Returns ok, "id\nsubject\ntitle" (or ""), error
function M.read(browser)
  return hs.osascript.applescript(string.format([[
tell application "%s"
  if (count of %s) is 0 then return ""
  if URL of %s does not start with "https://mail.google.com/" then return ""
  return %s
end tell
]], browser.app, browser.count, browser.page, browser.run))
end

function M.copyRef()
  local front = hs.application.frontmostApplication()
  local browser = front and browsers[front:bundleID()]
  if not browser then return hs.alert.show("Open an email in Safari or Chrome first") end

  local ok, result, err = M.read(browser)
  if not ok then
    print("gmail-id-hotkey: " .. hs.inspect(err))
    return hs.alert.show("Couldn't read " .. browser.app .. ". Check " .. browser.setting, 6)
  end

  local id, subject, title = tostring(result or ""):match("^(%x+)\n(.-)\n([^\n]*)$")
  if not id then return hs.alert.show("No open email found") end

  local account
  for found in title:gmatch("[%w._%%+-]+@[%w.-]+%.%a+") do account = found end

  hs.pasteboard.setContents(string.format('Gmail thread %s%s "%s"',
    id, account and (" (" .. account .. ")") or "", subject))
  hs.alert.show("Copied email ref: " .. subject)
end

M.browsers = browsers
M.hotkey = hs.hotkey.bind({ "ctrl", "alt", "cmd" }, "e", M.copyRef)
return M
