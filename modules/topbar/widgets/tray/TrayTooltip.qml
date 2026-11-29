import QtQuick
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// Small label under a tray icon, shown after the cursor rests on it.
TrayPopup {
    id: root

    property string title: ""
    property string description: ""
    property bool shown: false

    animated: false
    isOpen: shown && (title !== "" || description !== "")
    // Rounded up: a window narrower than the text by a fraction of a pixel would elide it.
    implicitWidth: Math.min(TrayConsts.Tooltip.MAX_WIDTH, Math.ceil(Math.max(titleText.implicitWidth, descText.visible ? descText.implicitWidth : 0)) + TrayConsts.Tooltip.PADDING_X)
    implicitHeight: col.implicitHeight + TrayConsts.Tooltip.PADDING_Y

    Column {
        id: col

        anchors.centerIn: parent
        width: parent.width - TrayConsts.Tooltip.PADDING_X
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
            maximumLineCount: TrayConsts.Tooltip.MAX_DESCRIPTION_LINES
            elide: Text.ElideRight
            text: root.description
            color: Appearance.colors.textSecondary
            font.family: Appearance.fonts.primary
            font.pixelSize: Appearance.fonts.sizes.sm
        }
    }
}
