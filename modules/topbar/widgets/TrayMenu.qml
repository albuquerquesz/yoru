import QtQuick
import Quickshell
import "../../common"

// DBusMenu of a tray item, drawn in the shell theme. Submenus replace the list
// (with a back row on top). The owner (Tray) decides when it is open and owns
// the focus grab that closes it on an outside click.
PopupWindow {
    id: root

    // The Item the menu hangs from, and the QsMenuHandle to show (SystemTrayItem.menu).
    property Item anchorItem: null
    property var menuHandle: null
    property bool isOpen: false

    signal closeRequested

    // Submenu entries currently drilled into (last = visible).
    property var stack: []
    readonly property var currentMenu: stack.length > 0 ? stack[stack.length - 1] : menuHandle
    readonly property int menuWidth: 240
    readonly property int pad: 6
    readonly property int rowHeight: 28

    color: "transparent"
    visible: isOpen || panel.opacity > 0
    implicitWidth: menuWidth + pad * 2
    implicitHeight: list.implicitHeight + pad * 2

    onIsOpenChanged: if (!isOpen)
        stack = []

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

    QsMenuOpener {
        id: opener
        menu: root.currentMenu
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

        Column {
            id: list

            x: root.pad
            y: root.pad
            width: root.menuWidth

            // Back row, only inside a submenu.
            Item {
                visible: root.stack.length > 0
                width: list.width
                height: visible ? root.rowHeight : 0

                Rectangle {
                    anchors.fill: parent
                    radius: Appearance.sizing.topbar.cardRadius / 2
                    color: backArea.containsMouse ? Appearance.colors.hoverSoft : "transparent"
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 8
                    width: parent.width - 16
                    elide: Text.ElideRight
                    text: "‹  " + (root.stack.length > 0 ? root.stack[root.stack.length - 1].text : "")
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

                delegate: Item {
                    id: entry

                    required property var modelData
                    readonly property bool separator: modelData.isSeparator
                    readonly property bool usable: modelData.enabled && !separator

                    width: list.width
                    height: separator ? 9 : root.rowHeight

                    Rectangle {
                        visible: entry.separator
                        anchors.verticalCenter: parent.verticalCenter
                        x: 8
                        width: parent.width - 16
                        height: 1
                        color: Appearance.colors.inputBorder
                    }

                    Rectangle {
                        visible: !entry.separator
                        anchors.fill: parent
                        radius: Appearance.sizing.topbar.cardRadius / 2
                        color: entry.usable && entryArea.containsMouse ? Appearance.colors.hoverSoft : "transparent"
                    }

                    Row {
                        visible: !entry.separator
                        anchors.verticalCenter: parent.verticalCenter
                        x: 8
                        width: parent.width - 16
                        spacing: 8
                        opacity: entry.modelData.enabled ? 1 : 0.45

                        // Check / radio mark.
                        Text {
                            visible: entry.modelData.buttonType !== QsMenuButtonType.None
                            width: 14
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: entry.modelData.checkState === Qt.Unchecked ? "" : (entry.modelData.buttonType === QsMenuButtonType.RadioButton ? "●" : "✓")
                            color: Appearance.colors.accent
                            font.family: Appearance.fonts.primary
                            font.pixelSize: Appearance.fonts.sizes.base
                        }

                        Image {
                            visible: entry.modelData.icon !== ""
                            width: visible ? 16 : 0
                            height: 16
                            anchors.verticalCenter: parent.verticalCenter
                            sourceSize: Qt.size(16, 16)
                            fillMode: Image.PreserveAspectFit
                            source: entry.modelData.icon
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - (entry.modelData.hasChildren ? 18 : 0)
                            elide: Text.ElideRight
                            text: entry.modelData.text
                            color: Appearance.colors.textPrimary
                            font.family: Appearance.fonts.primary
                            font.pixelSize: Appearance.fonts.sizes.base
                        }
                    }

                    Text {
                        visible: !entry.separator && entry.modelData.hasChildren
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        text: "›"
                        color: Appearance.colors.textMuted
                        font.family: Appearance.fonts.primary
                        font.pixelSize: Appearance.fonts.sizes.base
                    }

                    MouseArea {
                        id: entryArea
                        anchors.fill: parent
                        enabled: entry.usable
                        hoverEnabled: true
                        onClicked: {
                            if (entry.modelData.hasChildren) {
                                root.stack = root.stack.concat([entry.modelData]);
                            } else {
                                entry.modelData.triggered();
                                root.closeRequested();
                            }
                        }
                    }
                }
            }
        }
    }
}
