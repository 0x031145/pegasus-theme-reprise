import QtQuick 2.15
import "../core"

Text {
    property real tracking: 0.13

    color: Theme.textMuted
    font.family: Theme.sans
    font.weight: Font.DemiBold
    font.pixelSize: Theme.dp(19)
    font.letterSpacing: font.pixelSize * tracking
}
