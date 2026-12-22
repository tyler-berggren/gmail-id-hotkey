# safari-gmail-id-hotkey

Press **Ctrl+Option+Cmd+E** with an email open in Gmail in Safari to copy a reference you can paste to an AI agent:

```
Gmail thread 18c2f4a9b7d3e1f0 (you@example.com) "Q4 close questions"
```

The agent can open that thread ID directly, as long as it is connected to the same Gmail account.

A small [Hammerspoon](https://www.hammerspoon.org) script. No Safari extension.

## Install

```sh
git clone https://github.com/tyler-berggren/safari-gmail-id-hotkey.git
cd safari-gmail-id-hotkey
./install.sh
```

Then, in Safari:

1. **Settings → Advanced**: check **Show features for web developers**.
2. **Settings → Developer**: check **Allow JavaScript from Apple Events**.

Allow Hammerspoon to control Safari if macOS asks.

Update with `git pull` and reload Hammerspoon. Remove with `./install.sh --uninstall`.

## Good to know

- **Security:** with that setting on, any app you have allowed to control Safari can run scripts in your open pages, including Gmail.
- It reads Gmail's page markup, which Google can change at any time.
- It copies the conversation's ID, not a single message's.
- To change the shortcut, edit the last line of `safari-gmail-id-hotkey.lua`.

## License

MIT
