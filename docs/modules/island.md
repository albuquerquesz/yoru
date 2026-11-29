# Dynamic Island

The Dynamic Island is an optional replacement for the top bar: a macOS-style pill glued to the top edge of the screen, with concave "wave" flares where it meets the edge. It stays small, grows briefly to announce events, and opens into a popover on click. Back to the [documentation index](../README.md).

Enable it in Settings > General (the Top bar / Island mode switch) or set `layout.topbar.mode` to `"island"`:

```json
"layout": { "topbar": { "mode": "island" } },
"modules": {
    "island": {
        "autoCollapseMs": 2500,
        "expandOnHover": false,
        "closeOnLeave": false,
        "autoHide": false,
        "monitor": "",
        "reserveSpace": false,
        "events": ["player", "volume", "network"]
    }
}
```

The default mode is `"bar"` (the [top bar](topbar.md)). By default the Island reserves no screen space (handy on small laptop screens) and uses the same translucent surface style as the other widgets. It is drawn on a single monitor: `modules.island.monitor`, or the first screen when that is empty or not connected.

## Views

**Collapsed.** The pill shows, left to right: a mini waveform while audio plays (or a Spotify glyph, green while playing and dimmed while paused, when there is a track but no waveform), memory usage, the current workspace number badge, then the clock in the center, then the network state (Wi-Fi style icon, red when offline), a Bluetooth glyph while a device is connected, a tray glyph with the number of tray apps (with an accent dot while one asks for attention; `modules.tray.islandIndicator`), and a phone-style battery with a charge bolt (hidden without a laptop battery).

**Events.** Changes in `player` (a new track, or playback starting), `volume`, `network` and `tray` (a tray app starts asking for attention: the Island shows its icon, title and description) briefly grow the Island to show the new value, then it collapses again after `autoCollapseMs`. Events are ignored for the first moments after the shell starts. Voice dictation takes the Island over while recording, with the waveform and (optionally) the live text, see [Dictation](dictation.md).

**Popover.** Click the island (or use IPC) to open it; click again to close. It shows:

- the usual workspace switcher,
- a clock and date card,
- a grid of quick tiles, three per row: volume (drag the bar, scroll, click to mute), network, Bluetooth (while a device is connected), memory, battery (with time remaining; hidden without a battery) and the current Spotify track (click to play/pause, scroll to skip).

**Tray.** While any app has a tray icon, the bottom of the popover has a "Tray" section: the apps as a grid of large icons (up to six per row) with their names under them. Left click, right click (menu), middle click and scroll work as in the [bar tray](topbar.md#system-tray), and `modules.tray` (`blacklist`, `pinned`, `hidePassive`) applies; `collapse` does not, since the popover already is the compact view. The icon size is `modules.tray.islandIconSize` (default `28`) and `islandLabels` toggles the names. While one of these menus is open the Island stays open, even if the cursor leaves it (a tray menu is its own window), and goes back to its normal behavior when the menu closes.

**Wallpaper picker.** With `wallpaperInIsland` on (and the [wallpaper picker](wallpaper.md) enabled), the picker opens as a row of previews inside the Island: arrows or Tab to move, Enter to apply, Esc to close.

## Settings

| Key | Effect |
|---|---|
| `layout.topbar.mode` | `"island"` switches from the bar to the Island. |
| `modules.island.events` | Which events briefly expand the Island: any of `"player"`, `"volume"`, `"network"`, `"tray"` (an app asks for attention). Empty disables them. The default does not include `"tray"`. |
| `modules.island.autoCollapseMs` | How long an event stays visible (default `2500`). |
| `modules.island.expandOnHover` | Hovering also opens the popover; a click always does (default `false`). |
| `modules.island.closeOnLeave` | The popover closes shortly after the cursor leaves it (default `false`). |
| `modules.island.autoHide` | The Island is fully hidden and only appears while the cursor is at the top-center of the screen (an invisible strip `appearance.sizing.island.hotspotWidth` wide), hiding again shortly after. It also appears for events, while recording and while the popover is open (default `false`). |
| `modules.island.monitor` | Output name such as `"eDP-1"`; empty means the first screen. |
| `modules.island.reserveSpace` | Reserve `sizing.island.idleHeight` pixels at the top of its monitor so tiled windows do not go under it. The zone stays fixed while the Island expands. No effect with `autoHide` (default `false`). |
| `modules.island.showTranscript` | Show the live dictation text next to the waveform (default `true`). |
| `modules.island.showWorkspace` | Show the workspace number badge in the collapsed Island (default `true`). |
| `modules.island.wallpaperInIsland` | Open the wallpaper picker inside the Island instead of the overlay. Needs `modules.wallpaper.enabled` (default `false`). |

Sizing lives in `appearance.sizing.island`: `idleHeight`, `idleWidth`, `radius`, `padding`, `maxWidth`, `openMargin`, `flare`, `hiddenHeight` and `hotspotWidth`; Settings > Dynamic Island > Size and shape edits them. See the [full key reference](../configuration.md#modules) and [sizing.island](../configuration.md#sizingisland).

## IPC

```sh
qs -p ~/.config/quickshell/yoru ipc call island toggle     # also: expand, collapse
```

See [IPC](../ipc.md#island). The target only exists in island mode.

## Tips

- Settings > Displays lets you pick which display the Island uses.
- The top bar zone settings are not used in island mode (the Top bar page says so).
- The Island's own labels ("Muted", "Connected", ...) are not translated yet.
