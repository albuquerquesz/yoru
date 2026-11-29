import QtQuick
import Quickshell
import "../../common"

// Popover with the tray items collapsed behind the "⋯" button. Its icons behave
// like the ones in the bar: they ask the owner (Tray) to open their menu.
PopupWindow {
    id: root

    property Item anchorItem: null
    property bool isOpen: false
    property var items: []
    property int iconSize: 16
    property int spacing: 6
    property var menuItem: null
    readonly property int pad: 8
    readonly property int columns: Math.max(1, Math.min(6, items.length))

    signal menuToggled(var item, Item anchor)
    signal itemActivated

    color: "transparent"
    visible: isOpen || panel.opacity > 0
    implicitWidth: grid.implicitWidth + pad * 2
    implicitHeight: grid.implicitHeight + pad * 2

    anchor {
        item: root.anchorItem
        adjustment: PopupAdjustment.SlideX
        rect {
            x: 0
            y: root.anchorItem ? root.anchorItem.height + 8 : 0
            width: root.anchorItem ? root.anchorItem.width : 0
            height: 1
        }
    }

    Rectangle {
        id: panel

        anchors.fill: parent
        color: Appearance.colors.popoverSurface
        radius: Appearance.sizing.topbar.cardRadius
        border.width: 1
        border.color: Appearance.colors.inputBorder
        opacity: root.isOpen ? 1 : 0

        Behavior on opacity {
            NumberAnimation {
                duration: Appearance.animation.fast
                easing.type: Appearance.animationCurves.outCubic
            }
        }

        Grid {
            id: grid

            x: root.pad
            y: root.pad
            columns: root.columns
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
}
