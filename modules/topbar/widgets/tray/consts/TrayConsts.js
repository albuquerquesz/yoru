.pragma library

// Fixed sizes, timings and glyphs of the system tray widget. Colors, radii and
// fonts come from Appearance; only tray-specific values live here.

// Every popup (menu, hover label, overflow) hangs this far below its anchor.
var Popup = {
    OFFSET_Y: 8
};

// The bar widget.
var Widget = {
    CARD_PADDING: 12,
    EMBEDDED_PADDING: 4,
    CARD_EXTRA_HEIGHT: 15, // same extra height the other top bar cards add to their text
    REOPEN_GUARD_MS: 250 // a click that just closed a popup must not reopen it
};

// One icon (and the "⋯" button, which is the same size).
var Item = {
    HIT_PADDING: 8, // clickable area beyond the icon, per axis
    ATTENTION_DOT: 7,
    PASSIVE_OPACITY: 0.55
};

var Tooltip = {
    DELAY_MS: 500,
    MAX_WIDTH: 320,
    PADDING_X: 20,
    PADDING_Y: 14,
    MAX_DESCRIPTION_LINES: 4
};

var Overflow = {
    MAX_COLUMNS: 6,
    PADDING: 8
};

var Menu = {
    WIDTH: 240,
    PADDING: 6,
    ROW_HEIGHT: 28,
    SEPARATOR_HEIGHT: 9,
    ROW_INSET: 8,
    ROW_SPACING: 8,
    MARK_WIDTH: 14,
    ICON_SIZE: 16,
    ARROW_WIDTH: 18,
    ARROW_MARGIN: 10,
    DISABLED_OPACITY: 0.45
};

var Glyph = {
    MORE: "⋯",
    CHECK: "✓",
    RADIO: "●",
    BACK: "‹",
    SUBMENU: "›"
};
