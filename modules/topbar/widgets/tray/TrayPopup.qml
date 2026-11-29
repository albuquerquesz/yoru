import QtQuick
import Quickshell
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// Base of every tray popup (item menu, hover label, overflow): a window hanging
// below `anchorItem` with the opaque popover surface, rounded and bordered. Children
// go inside the panel. `isOpen` fades it in and out (`animated: false` makes it instant).
PopupWindow {
    id: root

    property Item anchorItem: null
    property bool isOpen: false
    property bool animated: true
    default property alias content: panel.data

    color: "transparent"
    visible: isOpen || panel.opacity > 0

    anchor {
        item: root.anchorItem
        adjustment: PopupAdjustment.SlideX
        rect {
            x: 0
            y: root.anchorItem ? root.anchorItem.height + TrayConsts.Popup.OFFSET_Y : 0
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
            enabled: root.animated
            NumberAnimation {
                duration: Appearance.animation.fast
                easing.type: Appearance.animationCurves.outCubic
            }
        }
    }
}
