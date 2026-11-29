import QtQuick
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// The "⋯" button that opens the popover with the collapsed tray items.
Item {
    id: root

    property int iconSize: 16
    property bool open: false

    signal clicked

    implicitWidth: iconSize + TrayConsts.Item.HIT_PADDING
    implicitHeight: iconSize + TrayConsts.Item.HIT_PADDING

    Rectangle {
        anchors.fill: parent
        radius: Appearance.sizing.topbar.cardRadius / 2
        color: area.containsMouse || root.open ? Appearance.colors.hoverSoft : "transparent"
    }
    Text {
        anchors.centerIn: parent
        text: TrayConsts.Glyph.MORE
        color: Appearance.colors.textPrimary
        font.family: Appearance.fonts.primary
        font.pixelSize: Appearance.fonts.sizes.base
        font.bold: true
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
