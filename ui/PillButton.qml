import QtQuick 2.15
import "../core"

Rectangle {
    id: root

    property string label: "Play"
    property bool ghost: false
    property bool focused: false
    property bool dimmed: false

    height: Theme.dp(78)
    width: content.width + Theme.dp(root.ghost ? 76 : 92)
    radius: height / 2
    color: root.ghost ? Theme.surface : Theme.text
    border.width: root.ghost ? Math.max(1, Theme.dp(2)) : 0
    border.color: Theme.surfaceBorder

    opacity: root.dimmed ? 0.5 : 1.0
    scale: root.focused ? 1.04 : 1.0

    Behavior on opacity {
        NumberAnimation { duration: Theme.durQuick; easing.type: Easing.OutCubic }
    }
    Behavior on scale {
        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutQuint }
    }

    Loader {
        anchors.fill: parent
        active: root.focused
        sourceComponent: FocusRing {
            cornerRadius: root.radius
            gapWidth: Theme.dp(6)
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Theme.dp(16)

        Canvas {
            visible: !root.ghost
            width: Theme.dp(22); height: Theme.dp(24)
            anchors.verticalCenter: parent.verticalCenter
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = Theme.onLight;
                ctx.beginPath();
                ctx.moveTo(width * 0.09, 0);
                ctx.lineTo(width, height / 2);
                ctx.lineTo(width * 0.09, height);
                ctx.closePath();
                ctx.fill();
            }
        }
        Text {
            text: root.label
            color: root.ghost ? Theme.text : Theme.onLight
            font.family: Theme.sans
            font.weight: root.ghost ? Font.Medium : Font.DemiBold
            font.pixelSize: Theme.dp(root.ghost ? 25 : 27)
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
