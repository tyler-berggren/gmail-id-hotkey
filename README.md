# Gmail ID hotkey

Press **Ctrl+Option+Cmd+E** with an email open in Gmail in Safari or Chrome to copy a reference you can paste to an AI agent:

```
Gmail thread 18c2f4a9b7d3e1f0 (you@example.com) "Q4 close questions"
```

The agent can open that thread ID directly, as long as it is connected to the same Gmail account.

A small [Hammerspoon](https://www.hammerspoon.org) script. No browser extension.

## Install

```sh
git clone https://github.com/tyler-berggren/gmail-id-hotkey.git
cd gmail-id-hotkey
./install.sh
```

Then turn on one setting in each browser you use:

- **Safari:** **Settings → Advanced**, check **Show features for web developers**. Then **Settings → Developer**, check **Allow JavaScript from Apple Events**.
- **Chrome:** **View → Developer → Allow JavaScript from Apple Events**.

Allow Hammerspoon to control the browser if macOS asks.

Update with `git pull` and reload Hammerspoon. Remove with `./install.sh --uninstall`.

## Good to know

- **Security:** with that setting on, any app you have allowed to control the browser can run scripts in your open pages, including Gmail.
- It reads Gmail's page markup, which Google can change at any time.
- It copies the conversation's ID, not a single message's.
- To change the shortcut, edit the `hs.hotkey.bind` line in `gmail-id-hotkey.lua`.

## License

MIT
