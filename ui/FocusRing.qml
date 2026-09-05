import QtQuick 2.15
import QtGraphicalEffects 1.15
import "../core"

Item {
    id: root

    property real cornerRadius: Theme.dp(Theme.radiusCover)

    readonly property real ringWidth: Theme.dp(4)
    readonly property real haloWidth: Theme.dp(10)

    RectangularGlow {
        anchors.fill: parent
        anchors.verticalCenterOffset: Theme.dp(18)
        glowRadius: Theme.dp(22)
        color: Qt.rgba(0, 0, 0, 0.55)
        cornerRadius: root.cornerRadius + glowRadius
        z: -1
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -(root.ringWidth + root.haloWidth)
        radius: root.cornerRadius + root.ringWidth + root.haloWidth
        color: "transparent"
        border.width: root.haloWidth
        border.color: Qt.rgba(1, 1, 1, 0.10)
        antialiasing: true
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -root.ringWidth
        radius: root.cornerRadius + root.ringWidth
        color: "transparent"
        border.width: root.ringWidth
        border.color: "#ffffff"
        antialiasing: true
    }
}
