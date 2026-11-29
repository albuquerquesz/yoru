import QtQuick
import "../../common"
import "../../../services"
import "../controls"
import "../rows"
import "../scaffold"
import "../views"
import "../consts/layout.js" as LayoutConsts

SettingsPage {
    id: root

    readonly property bool islandMode: Settings.get("layout.topbar.mode") === LayoutConsts.TopbarMode.ISLAND
    readonly property bool pollOverridden: Settings.memoryPollMs !== Number(Settings.get("layout.topbar.memoryPollMs"))

    SettingsNote {
        visible: root.islandMode
        text: I18n.tr("topbar.note.islandMode")
    }

    ZoneEditor {}

    SettingsGroup {
        title: I18n.tr("topbar.group.tray")

        StepperRow {
            path: "modules.tray.iconSize"
            title: I18n.tr("topbar.tray.iconSize.label")
            description: I18n.tr("topbar.tray.iconSize.description")
            from: 8
            to: 48
        }
        StepperRow {
            path: "modules.tray.spacing"
            title: I18n.tr("topbar.tray.spacing.label")
            description: I18n.tr("topbar.tray.spacing.description")
            from: 0
            to: 24
        }
        StepperRow {
            path: "modules.tray.islandIconSize"
            title: I18n.tr("topbar.tray.islandIconSize.label")
            description: I18n.tr("topbar.tray.islandIconSize.description")
            from: 16
            to: 48
        }
        SwitchRow {
            path: "modules.tray.islandIndicator"
            title: I18n.tr("topbar.tray.islandIndicator.label")
            description: I18n.tr("topbar.tray.islandIndicator.description")
        }
        SwitchRow {
            path: "modules.tray.islandLabels"
            title: I18n.tr("topbar.tray.islandLabels.label")
            description: I18n.tr("topbar.tray.islandLabels.description")
        }
        SwitchRow {
            path: "modules.tray.hidePassive"
            title: I18n.tr("topbar.tray.hidePassive.label")
            description: I18n.tr("topbar.tray.hidePassive.description")
        }
        SwitchRow {
            path: "modules.tray.collapse"
            title: I18n.tr("topbar.tray.collapse.label")
            description: I18n.tr("topbar.tray.collapse.description")
        }
        NavRow {
            title: I18n.tr("topbar.tray.manage.label")
            description: I18n.tr("topbar.tray.manage.description")
            target: "topbar/tray"
        }
    }

    SettingsGroup {
        title: I18n.tr("topbar.group.memory")

        SettingsRow {
            path: "layout.topbar.memoryPollMs"
            title: I18n.tr("topbar.memoryPoll.label")
            description: !root.pollOverridden ? I18n.tr("topbar.memoryPoll.description") : I18n.tr("topbar.memoryPoll.overridden")
            enabled: !root.pollOverridden

            YSlider {
                value: root.pollOverridden ? Settings.memoryPollMs : Number(Settings.get("layout.topbar.memoryPollMs"))
                from: 1000
                to: 30000
                stepSize: 1000
                displayScale: 1000
                unit: I18n.tr("common.unit.s")
                onCommitted: v => Settings.set("layout.topbar.memoryPollMs", v)
            }
        }
        NavRow {
            visible: root.pollOverridden
            title: I18n.tr("topbar.performance.label")
            description: I18n.tr("topbar.performance.description")
            target: "performance"
        }
    }

    SettingsGroup {
        SectionNavRow {
            title: I18n.tr("topbar.size.label")
            description: I18n.tr("topbar.size.description")
            target: "topbar/size"
            section: "appearance.sizing.topbar"
        }
    }
}
