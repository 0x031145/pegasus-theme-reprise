import QtQuick 2.15
import "../core"

Rectangle {
    id: root

    property string label: "Play"

    height: Theme.dp(78)
    width: content.width + Theme.dp(92)
    radius: height / 2
    color: Theme.text

    Row {
        id: content
        anchors.centerIn: parent
        spacing: Theme.dp(16)

        Canvas {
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
            color: Theme.onLight
            font.family: Theme.sans
            font.weight: Font.DemiBold
            font.pixelSize: Theme.dp(27)
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
