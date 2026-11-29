pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray

// The system tray model shared by the top bar widget, the Island popover and the
// Settings page: every registered StatusNotifierItem, filtered and ordered by
// `modules.tray` (blacklist, hidePassive, pinned, collapse).
//
// A blacklist / pinned entry matches an item by its `id` or its `title`
// (case-insensitive), because some apps publish an unstable id (it can carry a PID).
Singleton {
    id: root

    readonly property var cfg: Settings.modules.tray

    // Every registered item, in registration order.
    readonly property var allItems: SystemTray.items ? SystemTray.items.values : []

    // Items that pass blacklist and hidePassive, pinned first (in `pinned` order).
    readonly property var shown: {
        const hidePassive = cfg.hidePassive;
        const out = [];
        for (const item of allItems) {
            if (matchIndex(cfg.blacklist, item) >= 0)
                continue;
            if (hidePassive && item.status === Status.Passive)
                continue;
            out.push(item);
        }
        const rank = item => {
            const i = matchIndex(cfg.pinned, item);
            return i < 0 ? 1e6 : i;
        };
        // Stable sort: unpinned items keep their registration order.
        return out.map((item, i) => ({
                    item,
                    i
                })).sort((a, b) => (rank(a.item) - rank(b.item)) || (a.i - b.i)).map(e => e.item);
    }

    // With `collapse` only pinned items stay in the bar; the rest go to the overflow popover.
    readonly property var visibleItems: cfg.collapse ? shown.filter(item => matchIndex(cfg.pinned, item) >= 0) : shown
    readonly property var overflowItems: cfg.collapse ? shown.filter(item => matchIndex(cfg.pinned, item) < 0) : []

    // Index of the first list entry that names `item` (by id, then by title), or -1.
    function matchIndex(list, item) {
        if (!list || !item)
            return -1;
        const id = String(item.id ?? "").toLowerCase();
        const title = String(item.title ?? "").toLowerCase();
        for (let i = 0; i < list.length; i++) {
            const e = String(list[i]).toLowerCase();
            if (e.length > 0 && (e === id || e === title))
                return i;
        }
        return -1;
    }

    // The identifier written to the settings lists for `item`.
    function keyOf(item) {
        return String(item.id || item.title || "");
    }

    function isHidden(item) {
        return matchIndex(cfg.blacklist, item) >= 0;
    }

    function isPinned(item) {
        return matchIndex(cfg.pinned, item) >= 0;
    }

    function setHidden(item, hidden) {
        const list = Array.from(cfg.blacklist);
        const i = matchIndex(list, item);
        if (hidden && i < 0)
            list.push(keyOf(item));
        else if (!hidden && i >= 0)
            list.splice(i, 1);
        else
            return;
        Settings.set("modules.tray.blacklist", list);
    }

    function setPinned(item, pinned) {
        const list = Array.from(cfg.pinned);
        const i = matchIndex(list, item);
        if (pinned && i < 0)
            list.push(keyOf(item));
        else if (!pinned && i >= 0)
            list.splice(i, 1);
        else
            return;
        Settings.set("modules.tray.pinned", list);
    }
}
