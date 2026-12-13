import QtQuick 2.15
import "../core"

Item {
    id: root

    // [{ glyph: "A", label: "Launch" }, ...]
    property var hints: []
    property bool showClock: false
    property real sideMargin: Theme.dp(Theme.edgeMargin)

    // The B hint is a button for the mouse; the others name what is already clickable.
    signal backClicked()

    implicitHeight: Theme.dp(Theme.hintBarHeight)

    Row {
        anchors.left: parent.left
        anchors.leftMargin: root.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        spacing: Theme.dp(40)

        Repeater {
            model: root.hints

            Item {
                width: hint.width
                height: hint.height

                Row {
                    id: hint
                    spacing: Theme.dp(12)

                    ButtonGlyph {
                        glyph: modelData.glyph
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: modelData.label
                        color: Theme.textHint
                        font.family: Theme.sans
                        font.pixelSize: Theme.dp(21)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -Theme.dp(10)
                    enabled: modelData.glyph === "B"
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.backClicked()
                }
            }
        }
    }

    Text {
        visible: root.showClock
        anchors.right: parent.right
        anchors.rightMargin: root.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.clock
        color: Theme.textSecondary
        font.family: Theme.sans
        font.weight: Font.Medium
        font.pixelSize: Theme.dp(22)
    }
}
