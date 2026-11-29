import QtQuick
import Quickshell
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// One row of a tray item's menu: a separator, or a label with an optional
// check / radio mark, icon and submenu arrow. Clicking it either asks to drill
// into its submenu or reports that it ran.
Item {
    id: root

    required property var modelData // QsMenuEntry

    signal submenuRequested(var entry)
    signal ran

    readonly property bool separator: modelData.isSeparator
    readonly property bool usable: modelData.enabled && !separator

    height: separator ? TrayConsts.Menu.SEPARATOR_HEIGHT : TrayConsts.Menu.ROW_HEIGHT

    Rectangle {
        visible: root.separator
        anchors.verticalCenter: parent.verticalCenter
        x: TrayConsts.Menu.ROW_INSET
        width: parent.width - TrayConsts.Menu.ROW_INSET * 2
        height: 1
        color: Appearance.colors.inputBorder
    }

    Rectangle {
        visible: !root.separator
        anchors.fill: parent
        radius: Appearance.sizing.topbar.cardRadius / 2
        color: root.usable && area.containsMouse ? Appearance.colors.hoverSoft : "transparent"
    }

    Row {
        visible: !root.separator
        anchors.verticalCenter: parent.verticalCenter
        x: TrayConsts.Menu.ROW_INSET
        width: parent.width - TrayConsts.Menu.ROW_INSET * 2
        spacing: TrayConsts.Menu.ROW_SPACING
        opacity: root.modelData.enabled ? 1 : TrayConsts.Menu.DISABLED_OPACITY

        // Check / radio mark.
        Text {
            visible: root.modelData.buttonType !== QsMenuButtonType.None
            width: TrayConsts.Menu.MARK_WIDTH
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignHCenter
            text: root.modelData.checkState === Qt.Unchecked ? "" : (root.modelData.buttonType === QsMenuButtonType.RadioButton ? TrayConsts.Glyph.RADIO : TrayConsts.Glyph.CHECK)
            color: Appearance.colors.accent
            font.family: Appearance.fonts.primary
            font.pixelSize: Appearance.fonts.sizes.base
        }

        Image {
            visible: root.modelData.icon !== ""
            width: visible ? TrayConsts.Menu.ICON_SIZE : 0
            height: TrayConsts.Menu.ICON_SIZE
            anchors.verticalCenter: parent.verticalCenter
            sourceSize: Qt.size(TrayConsts.Menu.ICON_SIZE, TrayConsts.Menu.ICON_SIZE)
            fillMode: Image.PreserveAspectFit
            source: root.modelData.icon
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - x - (root.modelData.hasChildren ? TrayConsts.Menu.ARROW_WIDTH : 0)
            elide: Text.ElideRight
            text: root.modelData.text
            color: Appearance.colors.textPrimary
            font.family: Appearance.fonts.primary
            font.pixelSize: Appearance.fonts.sizes.base
        }
    }

    Text {
        visible: !root.separator && root.modelData.hasChildren
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: TrayConsts.Menu.ARROW_MARGIN
        text: TrayConsts.Glyph.SUBMENU
        color: Appearance.colors.textMuted
        font.family: Appearance.fonts.primary
        font.pixelSize: Appearance.fonts.sizes.base
    }

    MouseArea {
        id: area
        anchors.fill: parent
        enabled: root.usable
        hoverEnabled: true
        onClicked: {
            if (root.modelData.hasChildren) {
                root.submenuRequested(root.modelData);
            } else {
                root.modelData.triggered();
                root.ran();
            }
        }
    }
}
