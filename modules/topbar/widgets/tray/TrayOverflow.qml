import QtQuick
import "consts/TrayConsts.js" as TrayConsts

// Popover with the tray items collapsed behind the "⋯" button. Its icons behave
// like the ones in the bar: they ask the owner (Tray) to open their menu.
TrayPopup {
    id: root

    property var items: []
    property int iconSize: 16
    property int spacing: 6
    property var menuItem: null

    signal menuToggled(var item, Item anchor)
    signal itemActivated

    implicitWidth: grid.implicitWidth + TrayConsts.Overflow.PADDING * 2
    implicitHeight: grid.implicitHeight + TrayConsts.Overflow.PADDING * 2

    Grid {
        id: grid

        x: TrayConsts.Overflow.PADDING
        y: TrayConsts.Overflow.PADDING
        columns: Math.max(1, Math.min(TrayConsts.Overflow.MAX_COLUMNS, root.items.length))
        spacing: root.spacing

        Repeater {
            model: root.items

            delegate: TrayItem {
                required property var modelData

                item: modelData
                iconSize: root.iconSize
                menuOpen: root.menuItem === modelData
                onMenuToggled: (it, anchor) => root.menuToggled(it, anchor)
                onActivated: root.itemActivated()
            }
        }
    }
}
