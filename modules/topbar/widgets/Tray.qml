import QtQuick
import qs.services
import "tray"
import "tray/consts/TrayConsts.js" as TrayConsts
import "../../common"

// System tray: one icon per StatusNotifierItem registered on the session bus
// (see services/TrayService.qml for the filtering and ordering). Hidden while
// there is nothing to show. `card: false` drops the background, for hosts that
// provide their own (the Island popover). The popups and icons are in tray/.
Item {
    id: root

    property bool card: true

    readonly property var cfg: Settings.modules.tray
    readonly property var items: TrayService.visibleItems
    // Items behind the "⋯" button (only with modules.tray.collapse).
    readonly property var overflow: TrayService.overflowItems
    property bool overflowOpen: false
    readonly property real hPadding: card ? TrayConsts.Widget.CARD_PADDING : TrayConsts.Widget.EMBEDDED_PADDING

    // Nothing to show: zero width (the top bar drops the slot) and hidden.
    readonly property bool hasContent: items.length > 0 || overflow.length > 0

    visible: hasContent
    implicitWidth: hasContent ? row.implicitWidth + hPadding * 2 : 0
    implicitHeight: card ? metrics.height + TrayConsts.Widget.CARD_EXTRA_HEIGHT : row.implicitHeight

    function toggleOverflow() {
        if (overflowOpen) {
            host.closeAll();
            return;
        }
        if (host.justClosed())
            return;
        overflowOpen = true;
    }

    // The overflow popover cannot outlive its items.
    onOverflowChanged: if (overflow.length === 0)
        overflowOpen = false

    TextMetrics {
        id: metrics
        font.family: Appearance.fonts.primary
        font.pixelSize: Appearance.fonts.sizes.base
        text: "A"
    }

    Rectangle {
        visible: root.card
        anchors.fill: parent
        color: Appearance.colors.shellSurface
        radius: Appearance.sizing.topbar.cardRadius
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: root.cfg.spacing

        Repeater {
            model: root.items

            delegate: TrayItem {
                required property var modelData

                item: modelData
                iconSize: root.cfg.iconSize
                menuOpen: host.menuItem === modelData
                onMenuToggled: (it, anchor) => host.toggleMenu(it, anchor)
            }
        }

        TrayMoreButton {
            id: moreButton

            visible: root.overflow.length > 0
            iconSize: root.cfg.iconSize
            open: root.overflowOpen
            onClicked: root.toggleOverflow()
        }
    }

    TrayOverflow {
        id: overflowPopup

        anchorItem: moreButton
        isOpen: root.overflowOpen && root.overflow.length > 0
        items: root.overflow
        iconSize: root.cfg.iconSize
        spacing: root.cfg.spacing
        menuItem: host.menuItem
        onMenuToggled: (it, anchor) => host.toggleMenu(it, anchor)
        onItemActivated: host.closeAll()
    }

    TrayMenuHost {
        id: host

        extraWindows: [overflowPopup]
        extraOpen: root.overflowOpen
        onAllClosed: root.overflowOpen = false
    }

    // The Island keeps itself open while a menu is open.
    readonly property bool menuOpen: host.menuOpen
}
