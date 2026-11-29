import QtQuick
import Quickshell.Hyprland
import qs.services
import "../../common"

// System tray: one icon per StatusNotifierItem registered on the session bus
// (see services/TrayService.qml for the filtering and ordering). Hidden while
// there is nothing to show. `card: false` drops the background, for hosts that
// provide their own (the Island popover).
Item {
    id: root

    property bool card: true

    readonly property var cfg: Settings.modules.tray
    readonly property var items: TrayService.visibleItems
    readonly property real hPadding: card ? 12 : 4

    // The item whose menu is open, and the icon it hangs from.
    property var menuItem: null
    property Item menuAnchor: null
    readonly property bool menuOpen: menuItem !== null && menuAnchor !== null
    // A click on the bar clears the focus grab before it reaches the icon, so the
    // click that closed a menu must not reopen it.
    property double closedAt: 0

    visible: items.length > 0
    implicitWidth: visible ? row.implicitWidth + hPadding * 2 : 0
    implicitHeight: card ? metrics.height + 15 : row.implicitHeight

    function closeMenu() {
        if (menuOpen)
            closedAt = Date.now();
        menuItem = null;
        menuAnchor = null;
    }

    function toggleMenu(item, anchor) {
        if (menuItem === item) {
            closeMenu();
            return;
        }
        if (Date.now() - closedAt < 250)
            return;
        menuItem = item;
        menuAnchor = anchor;
    }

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
    }

    TrayMenu {
        id: menu

        anchorItem: root.menuAnchor
        menuHandle: root.menuItem ? root.menuItem.menu : null
        isOpen: root.menuOpen
        onCloseRequested: root.closeMenu()
    }

    HyprlandFocusGrab {
        windows: [menu]
        active: root.menuOpen
        onCleared: root.closeMenu()
    }
}
