import QtQuick 2.15
import "../core"

Item {
    id: root

    property var tabs: []
    property int currentIndex: 0
    onCurrentIndexChanged: underline.retarget()

    implicitHeight: Theme.dp(Theme.tabBarHeight)

    Row {
        id: labels
        anchors.left: parent.left
        anchors.leftMargin: Theme.dp(Theme.edgeMargin)
        anchors.verticalCenter: parent.verticalCenter
        // The canvas centres the whole tab item — label, 8px gap and 3px bar.
        anchors.verticalCenterOffset: -Math.round(Theme.dp(11) / 2)
        spacing: Theme.dp(44)

        Repeater {
            id: tabRepeater
            model: root.tabs
            onCountChanged: underline.retarget()
            onItemAdded: underline.retarget()

            Text {
                readonly property bool active: index === root.currentIndex

                text: modelData
                color: active ? Theme.text : Theme.textTab
                font.family: Theme.sans
                font.weight: active ? Font.DemiBold : Font.Medium
                font.pixelSize: Theme.dp(25)

                Behavior on color {
                    ColorAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                }
            }
        }
    }

    Rectangle {
        id: underline

        // itemAt() is not a binding source, so this is retargeted by hand.
        property Item target: null
        readonly property real baseWidth: Theme.dp(100)

        function retarget() {
            target = (root.currentIndex >= 0 && root.currentIndex < tabRepeater.count)
                     ? tabRepeater.itemAt(root.currentIndex) : null;
        }

        Component.onCompleted: retarget()

        width: baseWidth
        height: Math.max(2, Theme.dp(3))
        color: Theme.text
        antialiasing: true

        anchors.top: labels.bottom
        anchors.topMargin: Theme.dp(8)

        x: target ? labels.x + target.x : labels.x
        transform: Scale {
            origin.x: 0
            xScale: underline.target ? underline.target.width / underline.baseWidth : 1

            Behavior on xScale {
                NumberAnimation { duration: Theme.durNudge; easing.type: Easing.OutQuint }
            }
        }

        Behavior on x {
            NumberAnimation { duration: Theme.durNudge; easing.type: Easing.OutQuint }
        }
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: Theme.dp(Theme.edgeMargin)
        anchors.verticalCenter: parent.verticalCenter
        text: Theme.clock
        color: Theme.textSecondary
        font.family: Theme.sans
        font.weight: Font.Medium
        font.pixelSize: Theme.dp(22)
    }
}
