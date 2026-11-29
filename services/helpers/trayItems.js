.pragma library

// Pure helpers for the tray lists (modules.tray.blacklist / pinned). Entries are
// matched against an item by its `id` or its `title`, case-insensitively, because
// some apps publish an unstable id (it can carry a PID). Functions that change a
// list return a new array, or null when nothing would change.

// Index of the first entry that names `item` (by id, then by title), or -1.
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

// The entry written to a list for `item`.
function keyOf(item) {
    return String(item.id || item.title || "");
}

// Pinned items first, in `pinned` order; the rest keep their order (stable sort).
function sortByPinned(items, pinned) {
    const rank = item => {
        const i = matchIndex(pinned, item);
        return i < 0 ? Infinity : i;
    };
    return items.map((item, i) => ({
                item,
                i
            })).sort((a, b) => {
        const ra = rank(a.item);
        const rb = rank(b.item);
        if (ra !== rb)
            return ra < rb ? -1 : 1;
        return a.i - b.i;
    }).map(e => e.item);
}

function withEntry(list, item) {
    return matchIndex(list, item) >= 0 ? null : list.concat([keyOf(item)]);
}

function withoutEntry(list, item) {
    const i = matchIndex(list, item);
    return i < 0 ? null : withoutIndex(list, i);
}

function withoutIndex(list, index) {
    const out = list.slice();
    out.splice(index, 1);
    return out;
}

// `list` with the entry at `from` moved to `to`.
function moveEntry(list, from, to) {
    const out = list.slice();
    const [e] = out.splice(from, 1);
    out.splice(to, 0, e);
    return out;
}

// Items of `next` that were not in `prev` (by identity).
function added(prev, next) {
    return next.filter(item => prev.indexOf(item) < 0);
}
