import QtQuick
import Quickshell.Widgets
import "../../common"
import "../../../services"
import "../controls"
import "../rows"
import "../scaffold"

// Manages the tray items: which registered apps are shown, which are pinned (and
// in what order), and the hidden entries of apps that are not running right now.
// Writes modules.tray.blacklist and modules.tray.pinned.
SettingsPage {
    id: root

    readonly property var cfg: Appearance.sizing.settings
    readonly property var registered: TrayService.allItems
    readonly property var pinned: Array.from(Settings.get("modules.tray.pinned") ?? [])
    readonly property var hidden: Array.from(Settings.get("modules.tray.blacklist") ?? [])

    // Hidden entries that no registered item matches (the app is not running).
    readonly property var hiddenOffline: hidden.filter(e => !registered.some(it => TrayService.matchIndex([e], it) >= 0))

    function writeList(path, list) {
        Settings.set(path, list);
    }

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
            items: root.pinned.map(e => ({
                        key: e
                    }))
            emptyText: I18n.tr("topbar.trayPage.pinnedEmpty")
            onMoved: (from, to) => {
                const l = root.pinned.slice();
                const [it] = l.splice(from, 1);
                l.splice(to, 0, it);
                root.writeList("modules.tray.pinned", l);
            }
            onRemoveRequested: index => {
                const l = root.pinned.slice();
                l.splice(index, 1);
                root.writeList("modules.tray.pinned", l);
            }

            content: Component {
                Text {
                    property var modelData
                    property int index
                    text: modelData?.key ?? ""
                    elide: Text.ElideRight
                    color: Appearance.colors.textPrimary
                    font.family: Appearance.fonts.ui
                    font.pixelSize: Appearance.fonts.sizes.md
                }
            }
        }
    }

    SettingsGroup {
        visible: root.hiddenOffline.length > 0
        title: I18n.tr("topbar.trayPage.hiddenOffline")

        YReorderList {
            items: root.hiddenOffline.map(e => ({
                        key: e
                    }))
            onMoved: {}
            onRemoveRequested: index => {
                const entry = root.hiddenOffline[index];
                root.writeList("modules.tray.blacklist", root.hidden.filter(e => e !== entry));
            }

            content: Component {
                Text {
                    property var modelData
                    property int index
                    text: modelData?.key ?? ""
                    elide: Text.ElideRight
                    color: Appearance.colors.textPrimary
                    font.family: Appearance.fonts.ui
                    font.pixelSize: Appearance.fonts.sizes.md
                }
            }
        }
    }

    SettingsNote {
        text: I18n.tr("topbar.trayPage.note")
    }
}
