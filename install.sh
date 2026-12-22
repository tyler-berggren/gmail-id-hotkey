#!/bin/bash
# gmail-id-hotkey installer. macOS only.
#   ./install.sh               install or update (safe to re-run)
#   ./install.sh --uninstall   remove the hotkey
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HS_DIR="$HOME/.hammerspoon"
HS_INIT="$HS_DIR/init.lua"
HS_LINK="$HS_DIR/gmail-id-hotkey.lua"
BEGIN="-- BEGIN:gmail-id-hotkey (managed by install.sh)"
END="-- END:gmail-id-hotkey"

remove_block() {
  [ -f "$HS_INIT" ] || return 0
  # Writes through init.lua, so a symlinked one stays a symlink.
  local kept
  kept="$(awk -v b="$BEGIN" -v e="$END" '$0==b{s=1;next} $0==e{s=0;next} !s' "$HS_INIT")"
  printf '%s\n' "$kept" > "$HS_INIT"
}

reload_hammerspoon() {
  local hs; hs="$(command -v hs || true)"
  if pgrep -x Hammerspoon >/dev/null; then
    [ -n "$hs" ] && "$hs" -t 5 -c 'hs.timer.doAfter(0.2, hs.reload)' </dev/null >/dev/null 2>&1 && return 0
    killall Hammerspoon; sleep 1
  fi
  open -a Hammerspoon
}

case "${1:-}" in
  --uninstall)
    remove_block
    [ -L "$HS_LINK" ] && rm "$HS_LINK"
    reload_hammerspoon
    echo "Removed."
    exit 0 ;;
  "") ;;
  *) sed -n '2,4p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac

[ "$(uname)" = "Darwin" ] || { echo "macOS only." >&2; exit 1; }
if [ ! -d /Applications/Hammerspoon.app ]; then
  command -v brew >/dev/null || { echo "Install Hammerspoon first: https://www.hammerspoon.org" >&2; exit 1; }
  brew install --cask hammerspoon
fi
mkdir -p "$HS_DIR"
if [ -e "$HS_LINK" ] && [ ! -L "$HS_LINK" ]; then
  echo "$HS_LINK exists and isn't a link. Move it aside and re-run." >&2; exit 1
fi
ln -sfn "$HERE/gmail-id-hotkey.lua" "$HS_LINK"
remove_block
printf '%s\ngmailIdHotkey = require("gmail-id-hotkey")\n%s\n' "$BEGIN" "$END" >> "$HS_INIT"
reload_hammerspoon

cat <<'MSG'
Installed: Ctrl+Option+Cmd+E.
Allow JavaScript from Apple Events in each browser you use, once:
  Safari: Settings > Advanced > "Show features for web developers",
          then Settings > Developer > "Allow JavaScript from Apple Events".
  Chrome: View > Developer > "Allow JavaScript from Apple Events".
MSG
