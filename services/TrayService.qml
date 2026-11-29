pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import "helpers/trayItems.js" as TrayItems

// The system tray model shared by the top bar widget, the Island popover and the
// Settings page: every registered StatusNotifierItem, filtered and ordered by
// `modules.tray` (blacklist, hidePassive, pinned, collapse). The matching and list
// arithmetic is in helpers/trayItems.js; this singleton holds the state and writes
// the settings.
Singleton {
    id: root

    readonly property var cfg: Settings.modules.tray

    readonly property var pinnedEntries: Array.from(cfg.pinned)
    readonly property var hiddenEntries: Array.from(cfg.blacklist)

    // Every registered item, in registration order.
    readonly property var allItems: SystemTray.items ? SystemTray.items.values : []

    // Items that pass blacklist and hidePassive, pinned first (in `pinned` order).
    readonly property var shown: {
        const out = [];
        for (const item of allItems) {
            if (isHidden(item))
                continue;
            if (cfg.hidePassive && item.status === Status.Passive)
                continue;
            out.push(item);
        }
        return TrayItems.sortByPinned(out, pinnedEntries);
    }

    // With `collapse` only pinned items stay in the bar; the rest go to the overflow popover.
    readonly property var visibleItems: cfg.collapse ? shown.filter(item => isPinned(item)) : shown
    readonly property var overflowItems: cfg.collapse ? shown.filter(item => !isPinned(item)) : []

    // Shown items that ask for attention (NeedsAttention), and a signal when one starts to.
    readonly property var attentionItems: shown.filter(item => item.status === Status.NeedsAttention)
    property var attentionSeen: []

    signal attentionRaised(var item)

    onAttentionItemsChanged: {
        const raised = TrayItems.added(attentionSeen, attentionItems);
        attentionSeen = attentionItems;
        for (const item of raised)
            attentionRaised(item);
    }

    // Hidden entries that no registered item matches (the app is not running).
    readonly property var hiddenOffline: hiddenEntries.filter(e => !allItems.some(item => TrayItems.matchIndex([e], item) >= 0))

    function isHidden(item) {
        return TrayItems.matchIndex(hiddenEntries, item) >= 0;
    }

    function isPinned(item) {
        return TrayItems.matchIndex(pinnedEntries, item) >= 0;
    }

    function setHidden(item, hidden) {
        const next = hidden ? TrayItems.withEntry(hiddenEntries, item) : TrayItems.withoutEntry(hiddenEntries, item);
        if (next)
            Settings.set("modules.tray.blacklist", next);
    }

    function setPinned(item, pinned) {
        const next = pinned ? TrayItems.withEntry(pinnedEntries, item) : TrayItems.withoutEntry(pinnedEntries, item);
        if (next)
            Settings.set("modules.tray.pinned", next);
    }

    function movePinned(from, to) {
        Settings.set("modules.tray.pinned", TrayItems.moveEntry(pinnedEntries, from, to));
    }

    function removePinnedAt(index) {
        Settings.set("modules.tray.pinned", TrayItems.withoutIndex(pinnedEntries, index));
    }

    // Shows again a hidden entry (also when its app is not running).
    function showEntry(entry) {
        Settings.set("modules.tray.blacklist", hiddenEntries.filter(e => e !== entry));
    }
}
