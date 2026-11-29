import QtQuick
import Quickshell.Hyprland
import qs.services
import "tray"
import "tray/consts/TrayConsts.js" as TrayConsts
import "../../common"

// System tray: one icon per StatusNotifierItem registered on the session bus
// (see services/TrayService.qml for the filtering and ordering). Hidden while
// there is nothing to show. `card: false` drops the background, for hosts that
// provide their own (the Island popover). The popups and icons are in tray/.
Item {
    id: root

    property bool card: true

    readonly property var cfg: Settings.modules.tray
    readonly property var items: TrayService.visibleItems
    // Items behind the "⋯" button (only with modules.tray.collapse).
    readonly property var overflow: TrayService.overflowItems
    property bool overflowOpen: false
    readonly property real hPadding: card ? TrayConsts.Widget.CARD_PADDING : TrayConsts.Widget.EMBEDDED_PADDING

    // The item whose menu is open, and the icon it hangs from.
    property var menuItem: null
    property Item menuAnchor: null
    readonly property bool menuOpen: menuItem !== null && menuAnchor !== null
    // A click on the bar clears the focus grab before it reaches the icon, so the
    // click that closed a popup must not reopen it.
    property double closedAt: 0

    // Nothing to show: zero width (the top bar drops the slot) and hidden.
    readonly property bool hasContent: items.length > 0 || overflow.length > 0

    visible: hasContent
    implicitWidth: hasContent ? row.implicitWidth + hPadding * 2 : 0
    implicitHeight: card ? metrics.height + TrayConsts.Widget.CARD_EXTRA_HEIGHT : row.implicitHeight

    function closeMenu() {
        if (menuOpen)
            closedAt = Date.now();
        menuItem = null;
        menuAnchor = null;
    }

    function closeAll() {
        if (menuOpen || overflowOpen)
            closedAt = Date.now();
        overflowOpen = false;
        closeMenu();
    }

    function justClosed() {
        return Date.now() - closedAt < TrayConsts.Widget.REOPEN_GUARD_MS;
    }

    function toggleMenu(item, anchor) {
        if (menuItem === item) {
            closeMenu();
            return;
        }
        if (justClosed())
            return;
        menuItem = item;
        menuAnchor = anchor;
    }

    function toggleOverflow() {
        if (overflowOpen) {
            closeAll();
            return;
        }
        if (justClosed())
            return;
        overflowOpen = true;
    }

    // The overflow popover cannot outlive its items.
    onOverflowChanged: if (overflow.length === 0)
        overflowOpen = false

    TextMetrics {
        id: metrics
        font.family: Appearance.fonts.primary
        font.pixelSize: Appearance.fonts.sizes.base
        text: "A"
    }

    Rectangle {
        visible: root.card
        anchors.fill: parent
        color: Appearance.colors.shellSurface
        radius: Appearance.sizing.topbar.cardRadius
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: root.cfg.spacing

        Repeater {
            model: root.items

            delegate: TrayItem {
                required property var modelData

                item: modelData
                iconSize: root.cfg.iconSize
                menuOpen: root.menuItem === modelData
                onMenuToggled: (it, anchor) => root.toggleMenu(it, anchor)
            }
        }

        TrayMoreButton {
            id: moreButton

            visible: root.overflow.length > 0
            iconSize: root.cfg.iconSize
            open: root.overflowOpen
            onClicked: root.toggleOverflow()
        }
    }

    TrayOverflow {
        id: overflowPopup

        anchorItem: moreButton
        isOpen: root.overflowOpen && root.overflow.length > 0
        items: root.overflow
        iconSize: root.cfg.iconSize
        spacing: root.cfg.spacing
        menuItem: root.menuItem
        onMenuToggled: (it, anchor) => root.toggleMenu(it, anchor)
        onItemActivated: root.closeAll()
    }

    TrayMenu {
        id: menu

        anchorItem: root.menuAnchor
        menuHandle: root.menuItem ? root.menuItem.menu : null
        isOpen: root.menuOpen
        onCloseRequested: root.closeAll()
    }

    // One grab for the menu and the overflow popover: a click anywhere else closes both.
    HyprlandFocusGrab {
        windows: [menu, overflowPopup]
        active: root.menuOpen || root.overflowOpen
        onCleared: root.closeAll()
    }
}
