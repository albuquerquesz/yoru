import QtQuick
import "../../common"

// Label of one entry in a YReorderList (`content` Component): the entry's key.
Text {
    property var modelData
    property int index

    text: modelData?.key ?? ""
    elide: Text.ElideRight
    color: Appearance.colors.textPrimary
    font.family: Appearance.fonts.ui
    font.pixelSize: Appearance.fonts.sizes.md
}
