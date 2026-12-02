# Changelog

## 1.1.3 — 2026-12-02

- Light drag-and-drop DMG backdrop, matching the light PKG installer; the new
  icon reads on it and Finder labels stay legible in both system themes.

## 1.1.2 — 2026-12-02

### Icon
- Adaptive app icon in the macOS 26+ icon styles: Default (light tile), Dark,
  Clear and Tinted. The icon is an Icon Composer document compiled into `Assets.car`,
  so the system picks the right variant for the chosen "Icon & widget style".
- New mark: output lines with an active prompt.
- README and landing page use the new icon.

### Installer
- PKG background is light: macOS Installer draws its welcome text and step list in
  the label colour, and on the old dark backdrop it was unreadable.

## 1.1.1 — 2026-12-01

### Sessions
- **Copy IP** in the session context menu (and **Copy IP:port** for non-default ports);
  the value goes to the clipboard and the status bar.

### Session editor
- The login method picker (Password / Key / Agent) moved into **Connection**, right above
  the credential fields it controls, and is now segmented.
- `ProxyJump` moved to the **SSH** section; the separate Authentication section is gone.

### UI
- Toolbar, close-tab, broadcast and SFTP panel buttons now visibly react when pressed.
- Over the terminal overlay cards the cursor is an arrow instead of the text-selection
  I-beam inherited from the terminal view.

## 1.1.0 — 2026-11-26

### Passwords
- Saved passwords are unlocked with **Touch ID** once per launch instead of the
  "enter the login keychain password" dialog. Items written by another build are
  dropped at launch, so the system dialog can no longer appear.
- One password is reused for sessions with the same host/port/user (SSH, SFTP,
  tunnels, monitoring).

### SFTP
- One long-lived `sftp` session per tab: folder listings now cost a single round
  trip instead of a new process plus authentication for every command.
- Fixed the embedded editor failing to open files with
  `open local "...": No such file or directory`.
- Local list and editor share the right pane, so switching does not reset the
  split; added **Reconnect**; `Fetching…` progress lines no longer show up as
  errors.

### Tabs and panes
- Drag tabs to reorder — the strip rearranges live while dragging.
- Drop a tab onto a terminal pane to split it there.
- **4 panes** preset (tab menu, pane menu, Session menu).
- The tab strip no longer scrolls away vertically.

### Terminal
- Font size with `⌘=` / `⌘-` (9–28 pt), applied to all tabs and saved.
