import QtQuick
import qs.services
import "../common"
import "../topbar/widgets/tray"
import "consts/IslandTrayConsts.js" as IslandTrayConsts

// Tray section of the opened Island popover: the tray apps as a grid of large
// icons with their names under them (the Control Center tile language), instead
// of the bar's small inline icons. Same gestures and menus as the bar: the icons
// and the menu are the bar's (tray/). Hidden while no app has a tray icon.
Rectangle {
    id: root

    readonly property var cfg: Settings.modules.tray
    readonly property var items: TrayService.shown
    // The Island stays open while a menu is open (the menu is its own window, so
    // the pointer leaves the Island as soon as it moves onto it).
    readonly property bool menuOpen: host.menuOpen
    readonly property int columns: Math.max(1, Math.min(IslandTrayConsts.Section.COLUMNS, items.length))
    readonly property real cellWidth: (width - IslandTrayConsts.Section.PADDING * 2 - IslandTrayConsts.Section.SPACING * (columns - 1)) / columns

    visible: items.length > 0
    implicitHeight: visible ? column.implicitHeight + IslandTrayConsts.Section.PADDING * 2 : 0
    color: Appearance.colors.shellSurface
    radius: Appearance.sizing.topbar.cardRadius

    Column {
        id: column

        x: IslandTrayConsts.Section.PADDING
        y: IslandTrayConsts.Section.PADDING
        width: root.width - IslandTrayConsts.Section.PADDING * 2
        spacing: IslandTrayConsts.Section.SPACING

        Text {
            width: parent.width
            text: I18n.tr("island.tray.title")
            elide: Text.ElideRight
            color: Appearance.colors.textMuted
            font.family: Appearance.fonts.primary
            font.pixelSize: Appearance.fonts.sizes.sm
        }

        Grid {
            columns: root.columns
            columnSpacing: IslandTrayConsts.Section.SPACING
            rowSpacing: IslandTrayConsts.Section.SPACING

            Repeater {
                model: root.items

                delegate: Column {
                    id: cell

                    required property var modelData

                    width: root.cellWidth
                    spacing: IslandTrayConsts.Section.LABEL_GAP

                    TrayItem {
                        anchors.horizontalCenter: parent.horizontalCenter
                        item: cell.modelData
                        iconSize: root.cfg.islandIconSize
                        hitPadding: IslandTrayConsts.Section.BUTTON_PADDING
                        showTooltip: !root.cfg.islandLabels
                        menuOpen: host.menuItem === cell.modelData
                        onMenuToggled: (it, anchor) => host.toggleMenu(it, anchor)
                    }

                    Text {
                        visible: root.cfg.islandLabels
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: cell.modelData.title || cell.modelData.id
                        color: Appearance.colors.textSecondary
                        font.family: Appearance.fonts.primary
                        font.pixelSize: Appearance.fonts.sizes.xs
                    }
                }
            }
        }
    }

    TrayMenuHost {
        id: host
    }
}
