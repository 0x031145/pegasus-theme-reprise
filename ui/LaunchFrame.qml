import QtQuick 2.15
import QtGraphicalEffects 1.15
import "../core"

// The frame the theme hands over to: the launch splash renders this same
// component from its own process, so both sides must compose identically.
Item {
    id: frame

    property url boxSource
    property url tileSource
    property url logoSource
    property string title

    readonly property real artWidth: Theme.dp(480)
    readonly property real artHeight: Theme.dp(720)
    readonly property real artX: (width - artWidth) / 2
    readonly property real artY: (height - artHeight) / 2
    readonly property real artRadius: Theme.dp(Theme.radiusCover)

    property int sourceIndex: 0
    property url currentSource: ""
    property bool exhausted: false

    // Assigned rather than bound: the Image advances the index on load failure,
    // and a binding back onto its own source would loop.
    function pick() {
        var list = [boxSource, tileSource, logoSource];
        while (sourceIndex < list.length
               && (!list[sourceIndex] || list[sourceIndex].toString() === ""))
            sourceIndex++;
        currentSource = sourceIndex < list.length ? list[sourceIndex] : "";
        exhausted = sourceIndex >= list.length;
    }

    function reload() {
        sourceIndex = 0;
        pick();
    }

    onBoxSourceChanged: reload()
    onTileSourceChanged: reload()
    onLogoSourceChanged: reload()
    Component.onCompleted: reload()

    Rectangle {
        anchors.fill: parent
        color: Theme.ground
    }

    Item {
        id: art

        x: frame.artX
        y: frame.artY
        width: frame.artWidth
        height: frame.artHeight

        layer.enabled: true
        layer.smooth: true
        layer.effect: OpacityMask { maskSource: artMask }

        Image {
            anchors.fill: parent
            source: frame.currentSource
            fillMode: Image.PreserveAspectFit
            asynchronous: false
            mipmap: true

            onStatusChanged: {
                if (status === Image.Error) {
                    frame.sourceIndex++;
                    frame.pick();
                }
            }
        }
    }

    Rectangle {
        id: artMask

        x: art.x
        y: art.y
        width: art.width
        height: art.height
        radius: frame.artRadius
        color: "white"
        antialiasing: true
        visible: false
    }

    Text {
        anchors.centerIn: parent
        width: frame.artWidth
        visible: frame.exhausted
        text: frame.title
        color: Theme.text
        font.family: Theme.sans
        font.pixelSize: Theme.dp(44)
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
}
