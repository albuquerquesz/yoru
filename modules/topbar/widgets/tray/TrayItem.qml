import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// One tray icon. Left click activates (or opens the menu for menu-only items),
// right click opens the menu, middle click is the secondary action, the wheel
// scrolls. The owner (Tray) shows the menu: this item only asks for it.
Item {
    id: root

    required property var item // SystemTrayItem
    property int iconSize: 16
    property bool menuOpen: false
    // Clickable margin around the icon, and the hover label (the Island shows names instead).
    property int hitPadding: TrayConsts.Item.HIT_PADDING
    property bool showTooltip: true

    signal menuToggled(var item, Item anchor)
    signal activated

    readonly property bool attention: item.status === Status.NeedsAttention
    readonly property bool passive: item.status === Status.Passive

    implicitWidth: iconSize + hitPadding
    implicitHeight: iconSize + hitPadding

    Rectangle {
        anchors.fill: parent
        radius: Appearance.sizing.topbar.cardRadius / 2
        color: area.containsMouse || root.menuOpen ? Appearance.colors.hoverSoft : "transparent"
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: root.iconSize
        source: root.item.icon
        opacity: root.passive ? TrayConsts.Item.PASSIVE_OPACITY : 1
    }

    // NeedsAttention: accent dot on the icon's corner.
    Rectangle {
        visible: root.attention
        width: TrayConsts.Item.ATTENTION_DOT
        height: TrayConsts.Item.ATTENTION_DOT
        radius: TrayConsts.Item.ATTENTION_DOT / 2
        color: Appearance.colors.accent
        border.width: 1
        border.color: Appearance.colors.shellSurface
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 1
        anchors.topMargin: 1
    }

    // Hover label, after the cursor rests for a moment and no menu is open.
    Timer {
        id: tipDelay
        interval: TrayConsts.Tooltip.DELAY_MS
        running: root.showTooltip && area.containsMouse && !root.menuOpen
    }
    TrayTooltip {
        anchorItem: root
        shown: root.showTooltip && tipDelay.running === false && area.containsMouse && !root.menuOpen
        title: root.item.tooltipTitle || root.item.title
        description: root.item.tooltipDescription
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor

        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton) {
                if (root.item.onlyMenu && root.item.hasMenu)
                    root.menuToggled(root.item, root);
                else {
                    root.item.activate();
                    root.activated();
                }
            } else if (mouse.button === Qt.RightButton) {
                if (root.item.hasMenu)
                    root.menuToggled(root.item, root);
            } else if (mouse.button === Qt.MiddleButton) {
                root.item.secondaryActivate();
            }
        }

        onWheel: wheel => {
            if (wheel.angleDelta.y !== 0)
                root.item.scroll(wheel.angleDelta.y, false);
            if (wheel.angleDelta.x !== 0)
                root.item.scroll(wheel.angleDelta.x, true);
        }
    }
}
