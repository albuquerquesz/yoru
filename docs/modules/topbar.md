# Top bar

The top bar is the default system panel: a floating strip along the top edge with a workspace switcher, clock and a few status widgets, laid out in three zones you can rearrange. Back to the [documentation index](../README.md).

It is shown when `layout.topbar.mode` is `"bar"` (the default). Set the mode to `"island"` to use the [Dynamic Island](island.md) instead; the two never run together. Switch from Settings > General.

## Widgets

Each zone (`left`, `center`, `right`) is an ordered list of widget tokens.

| Token | What it shows |
|---|---|
| `workspaces` | Workspace buttons: a dot per workspace, the focused one highlighted. Click to switch. The count is at least `modules.workspaces.defaultCount` (5) and grows with the focused workspace id up to `maxCount` (10). |
| `clock` | Time as `hh:mm`. While [voice dictation](dictation.md) records, it crossfades into a waveform indicator. |
| `player` | The [music player](player.md) widget (only visible while a supported player is running). |
| `memory` | Used RAM in GB, read from `/proc/meminfo` every `layout.topbar.memoryPollMs` (never faster than 1 s). |
| `network` | An icon plus "Connected" or "Not connected" (red), based on whether a default route exists; it follows route changes (`ip monitor route`). |
| `bluetooth` | Shown only while a Bluetooth device is connected: its name, or the number of devices. |
| `volume` | Output volume. Scroll to change it in 5% steps; left-click opens `pavucontrol`; right-click opens `pw-top` in `foot`. |
| `battery` | UPower battery percentage with a level, charging or plugged icon; red at 15% or below; hidden on machines without a laptop battery. |
| `tray` | The system tray: one icon per app that publishes a StatusNotifierItem (see [System tray](#system-tray)). Hidden while no app has a tray icon. |

Defaults (`tray` is not placed by default; add it from Settings > Top bar): `left: ["workspaces"]`, `center: ["clock"]`, `right: ["player", "memory", "network", "bluetooth", "volume"]`. Move a token between arrays, or reorder it within one, to change where it renders: in Settings > Top bar each zone has a card with a "Move to" menu per widget and an "Add widget" menu for widgets not placed. Leaving a zone empty renders nothing there.

## System tray

The `tray` widget shows the status icons of background apps (OpenWhispr, Discord, Steam, Telegram, nm-applet, KeePassXC, Syncthing...) through the StatusNotifierItem (SNI / AppIndicator) protocol. Icons appear and disappear live as apps register and unregister.

| Input | Action |
|---|---|
| Left click | Activates the item (usually shows or hides its window). For menu-only items it opens the menu. |
| Right click | Opens the item's menu, drawn in the shell theme: entries, check and radio marks, separators and submenus (click a submenu to go in, the top row to go back). This is where *Quit* usually lives. |
| Middle click | The item's secondary action. |
| Scroll | Sent to the item (for example a volume control). |
| Hover | Shows the item's tooltip title and description. |

An item that reports `NeedsAttention` gets an accent dot, and a `Passive` item is dimmed (or hidden with `hidePassive`). A click anywhere outside the menu closes it.

Options live under `modules.tray` (see [Configuration](../configuration.md#modules)): `iconSize`, `spacing`, `hidePassive`, `blacklist`, `pinned`, `collapse`, `islandIconSize`, `islandIndicator` and `islandLabels`. `blacklist` entries are never shown. `pinned` entries come first, in the order listed. With `collapse` on, only pinned items stay in the bar and the rest sit behind a "⋯" button that opens a popover. An entry matches an item by its id or its title, case-insensitively. Some apps publish an id that changes between runs (it can include a process id), so use the title for those.

Settings > Top bar > Tray items lists the apps registered right now with a show/hide switch and a pin button, lets you reorder the pinned ones, and lists the hidden entries of apps that are not running so you can show them again.

The tray also appears in the opened [Dynamic Island](island.md), as a section of large icons with names (`islandIconSize`, `islandLabels`), plus a glyph with the app count on the collapsed pill (`islandIndicator`) and, with `"tray"` in `modules.island.events`, a brief expansion when an app asks for attention; it does not use the bar zones.

## Voice dictation

If dictation is enabled, a transcript pill floats under the bar while recording; see [Dictation](dictation.md).

## Related settings

- Layout keys: [`layout.topbar.*`](../configuration.md#layout) (zones, mode, memory polling).
- Tray: [`modules.tray.*`](../configuration.md#modules) (icon size, spacing, hidden, pinned and collapsed items).
- Workspace bounds: [`modules.workspaces.*`](../configuration.md#modules).
- Size: Settings > Top bar > Top bar size (`appearance.sizing.topbar`: card radius, workspace dot sizes), see [Configuration](../configuration.md#sizingtopbar).
- Performance: a [performance profile](../configuration.md#performance-profiles) can slow the memory polling; the Top bar page links to it when overridden.

## Tips

- The Island popover reuses the workspace switcher, the tray and the memory, battery and Bluetooth logic, but it does not use the zones: its layout is fixed.
- `network` only reports whether there is a default route. For Wi-Fi details use Settings > Network.
- The volume widget needs `pavucontrol` and `foot` installed for the click actions, see [Installation](../installation.md#dependencies).
