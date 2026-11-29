import QtQuick
import Quickshell.Widgets
import "../../common"
import "../../../services"
import "../controls"
import "../rows"
import "../scaffold"
import "../views"

// Manages the tray items: which registered apps are shown, which are pinned (and
// in what order), and the hidden entries of apps that are not running right now.
// Writes modules.tray.blacklist and modules.tray.pinned.
SettingsPage {
    id: root

    readonly property var cfg: Appearance.sizing.settings
    readonly property var registered: TrayService.allItems

    SettingsNote {
        visible: root.registered.length === 0
        text: I18n.tr("topbar.trayPage.noneNote")
    }

    SettingsGroup {
        visible: root.registered.length > 0
        title: I18n.tr("topbar.trayPage.items")

        Repeater {
            model: root.registered

            delegate: SettingsRow {
                id: itemRow

                required property var modelData
                readonly property bool isHidden: TrayService.isHidden(modelData)
                readonly property bool isPinned: TrayService.isPinned(modelData)

                title: modelData.title || modelData.id
                description: modelData.id

                Row {
                    spacing: root.cfg.rowGap / 2

                    IconImage {
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 16
                        source: itemRow.modelData.icon
                    }
                    YButton {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !itemRow.isHidden
                        variant: itemRow.isPinned ? "primary" : "outline"
                        text: itemRow.isPinned ? I18n.tr("topbar.trayPage.unpin") : I18n.tr("topbar.trayPage.pin")
                        onClicked: TrayService.setPinned(itemRow.modelData, !itemRow.isPinned)
                    }
                    YSwitch {
                        anchors.verticalCenter: parent.verticalCenter
                        checked: !itemRow.isHidden
                        onToggled: value => TrayService.setHidden(itemRow.modelData, !value)
                    }
                }
            }
        }
    }

    SettingsGroup {
        title: I18n.tr("topbar.trayPage.pinned")

        YReorderList {
            items: TrayService.pinnedEntries.map(e => ({
                        key: e
                    }))
            emptyText: I18n.tr("topbar.trayPage.pinnedEmpty")
            onMoved: (from, to) => TrayService.movePinned(from, to)
            onRemoveRequested: index => TrayService.removePinnedAt(index)

            content: Component {
                ListEntryText {}
            }
        }
    }

    SettingsGroup {
        visible: TrayService.hiddenOffline.length > 0
        title: I18n.tr("topbar.trayPage.hiddenOffline")

        YReorderList {
            items: TrayService.hiddenOffline.map(e => ({
                        key: e
                    }))
            onRemoveRequested: index => TrayService.showEntry(TrayService.hiddenOffline[index])

            content: Component {
                ListEntryText {}
            }
        }
    }

    SettingsNote {
        text: I18n.tr("topbar.trayPage.note")
    }
}
