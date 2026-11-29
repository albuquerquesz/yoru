import QtQuick
import Quickshell
import "../../common"

// Small label under a tray icon, shown after the cursor rests on it.
PopupWindow {
    id: root

    property Item anchorItem: null
    property string title: ""
    property string description: ""
    property bool shown: false

    color: "transparent"
    visible: shown && (title !== "" || description !== "")
    implicitWidth: Math.min(320, Math.max(titleText.implicitWidth, descText.visible ? descText.implicitWidth : 0) + 20)
    implicitHeight: col.implicitHeight + 14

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
        anchors.fill: parent
        color: Appearance.colors.popoverSurface
        radius: Appearance.sizing.topbar.cardRadius
        border.width: 1
        border.color: Appearance.colors.inputBorder

        Column {
            id: col
            anchors.centerIn: parent
            width: parent.width - 20
            spacing: 2

            Text {
                id: titleText
                visible: root.title !== ""
                width: parent.width
                elide: Text.ElideRight
                text: root.title
                color: Appearance.colors.textPrimary
                font.family: Appearance.fonts.primary
                font.pixelSize: Appearance.fonts.sizes.base
                font.bold: true
            }
            Text {
                id: descText
                visible: root.description !== ""
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
                text: root.description
                color: Appearance.colors.textSecondary
                font.family: Appearance.fonts.primary
                font.pixelSize: Appearance.fonts.sizes.sm
            }
        }
    }
}
