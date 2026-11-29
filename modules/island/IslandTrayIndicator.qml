import QtQuick
import qs.services
import "../common"
import "consts/IslandTrayConsts.js" as IslandTrayConsts

// Tray glance on the right of the collapsed pill: a tray glyph and how many apps
// are in the tray, with an accent dot while one of them asks for attention.
// Hidden without tray apps or when modules.tray.islandIndicator is off.
Row {
    id: root

    readonly property int count: TrayService.shown.length
    readonly property bool attention: TrayService.attentionItems.length > 0

    visible: Settings.modules.tray.islandIndicator && count > 0
    spacing: IslandTrayConsts.Indicator.SPACING

    Item {
        anchors.verticalCenter: parent.verticalCenter
        width: glyph.implicitWidth
        height: glyph.implicitHeight

        Text {
            id: glyph
            text: IslandTrayConsts.Indicator.GLYPH
            color: Appearance.colors.textPrimary
            font.family: Appearance.fonts.primary
            font.pixelSize: Appearance.fonts.sizes.base
        }

        Rectangle {
            visible: root.attention
            width: IslandTrayConsts.Indicator.DOT
            height: IslandTrayConsts.Indicator.DOT
            radius: IslandTrayConsts.Indicator.DOT / 2
            color: Appearance.colors.accent
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: -2
            anchors.topMargin: -1
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.count
        color: Appearance.colors.textSecondary
        font.family: Appearance.fonts.primary
        font.pixelSize: Appearance.fonts.sizes.sm
        font.bold: true
    }
}
