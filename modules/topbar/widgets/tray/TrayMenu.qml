import QtQuick
import Quickshell
import "../../../common"
import "consts/TrayConsts.js" as TrayConsts

// DBusMenu of a tray item, drawn in the shell theme. Submenus replace the list
// (with a back row on top). The owner (Tray) decides when it is open and owns
// the focus grab that closes it on an outside click.
TrayPopup {
    id: root

    // The QsMenuHandle to show (SystemTrayItem.menu).
    property var menuHandle: null

    signal closeRequested

    // Submenu entries currently drilled into (last = visible).
    property var stack: []
    readonly property var currentMenu: stack.length > 0 ? stack[stack.length - 1] : menuHandle

    implicitWidth: TrayConsts.Menu.WIDTH + TrayConsts.Menu.PADDING * 2
    implicitHeight: list.implicitHeight + TrayConsts.Menu.PADDING * 2

    onIsOpenChanged: if (!isOpen)
        stack = []

    QsMenuOpener {
        id: opener
        menu: root.currentMenu
    }

    Column {
        id: list

        x: TrayConsts.Menu.PADDING
        y: TrayConsts.Menu.PADDING
        width: TrayConsts.Menu.WIDTH

        // Back row, only inside a submenu.
        Item {
            visible: root.stack.length > 0
            width: list.width
            height: visible ? TrayConsts.Menu.ROW_HEIGHT : 0

            Rectangle {
                anchors.fill: parent
                radius: Appearance.sizing.topbar.cardRadius / 2
                color: backArea.containsMouse ? Appearance.colors.hoverSoft : "transparent"
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                x: TrayConsts.Menu.ROW_INSET
                width: parent.width - TrayConsts.Menu.ROW_INSET * 2
                elide: Text.ElideRight
                text: TrayConsts.Glyph.BACK + "  " + (root.stack.length > 0 ? root.stack[root.stack.length - 1].text : "")
                color: Appearance.colors.textSecondary
                font.family: Appearance.fonts.primary
                font.pixelSize: Appearance.fonts.sizes.base
                font.bold: true
            }
            MouseArea {
                id: backArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.stack = root.stack.slice(0, -1)
            }
        }

        Repeater {
            model: opener.children

            delegate: TrayMenuEntry {
                width: list.width
                onSubmenuRequested: entry => root.stack = root.stack.concat([entry])
                onRan: root.closeRequested()
            }
        }
    }
}
