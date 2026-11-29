.pragma library

// Layout of the tray section in the opened Island popover.
var Section = {
    PADDING: 14,
    SPACING: 10,
    COLUMNS: 6,
    BUTTON_PADDING: 18, // clickable margin around each icon
    LABEL_GAP: 4
};

// The tray indicator on the right of the collapsed pill.
var Indicator = {
    GLYPH: "󰀻",
    DOT: 6,
    SPACING: 4
};

// The attention event view (an app asked for attention).
var Event = {
    ICON_SIZE: 20,
    DESCRIPTION_MAX_WIDTH: 160,
    RESERVED_WIDTH: 140 // badge, icon and gaps taken out of the pill's max width
};
