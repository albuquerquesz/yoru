import QtQuick
import Quickshell.Hyprland
import "consts/TrayConsts.js" as TrayConsts

// Owns the open menu of a tray: which item's menu is shown and the icon it hangs
// from, the menu window, and one focus grab so a click anywhere else closes the
// menu (and the owner's extra popup, if any). Used by the bar widget and by the
// Island section, which both just forward their icons' `menuToggled` here.
Item {
    id: root

    // Another popup the grab must keep alive (the overflow popover), and whether it is open.
    property var extraWindows: []
    property bool extraOpen: false

    // The item whose menu is open, and the icon it hangs from.
    property var menuItem: null
    property Item menuAnchor: null
    readonly property bool menuOpen: menuItem !== null && menuAnchor !== null
    // A click on the bar clears the focus grab before it reaches the icon, so the
    // click that closed a popup must not reopen it.
    property double closedAt: 0

    // The grab was cleared or the menu asked to close: the owner closes its extra popup too.
    signal allClosed

    function justClosed() {
        return Date.now() - closedAt < TrayConsts.Widget.REOPEN_GUARD_MS;
    }

    function closeMenu() {
        if (menuOpen)
            closedAt = Date.now();
        menuItem = null;
        menuAnchor = null;
    }

    function closeAll() {
        if (menuOpen || extraOpen)
            closedAt = Date.now();
        closeMenu();
        allClosed();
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

    TrayMenu {
        id: menu

        anchorItem: root.menuAnchor
        menuHandle: root.menuItem ? root.menuItem.menu : null
        isOpen: root.menuOpen
        onCloseRequested: root.closeAll()
    }

    HyprlandFocusGrab {
        windows: [menu].concat(root.extraWindows)
        active: root.menuOpen || root.extraOpen
        onCleared: root.closeAll()
    }
}
