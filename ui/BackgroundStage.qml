import QtQuick 2.15
import QtGraphicalEffects 1.15
import "../core"

Item {
    id: root

    property url source
    property real blurRadius: 18

    readonly property real zoomLow: 1.02
    readonly property real zoomHigh: 1.10
    readonly property real driftRangeX: Theme.dp(48)
    readonly property real driftRangeY: Theme.dp(28)

    property bool showA: true
    property url pending

    onSourceChanged: {
        if (source == "") {
            pending = "";
            a.source = "";
            b.source = "";
            return;
        }
        pending = source;
        var incoming = showA ? b : a;
        incoming.source = source;
        // Re-setting an already-loaded source emits no statusChanged; commit inline.
        if (incoming.status === Image.Ready)
            _commit(incoming);
    }

    function _commit(layer) {
        if (layer.source != pending || pending == "")
            return;
        if ((showA && layer === b) || (!showA && layer === a)) {
            showA = !showA;
            restartAmbient();
        }
    }

    function restartAmbient() {
        zoomAnim.to = (motion.scale > (zoomLow + zoomHigh) / 2) ? zoomLow : zoomHigh;
        driftXAnim.to = (bgTranslate.x > 0) ? -driftRangeX : driftRangeX;
        driftYAnim.to = (bgTranslate.y > 0) ? -driftRangeY : driftRangeY;
        zoomAnim.restart();
        driftXAnim.restart();
        driftYAnim.restart();
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.ground
    }

    Item {
        id: motionSource
        anchors.fill: parent

        Item {
            id: motion
            anchors.centerIn: parent
            width: parent.width * 1.2
            height: parent.height * 1.2
            scale: root.zoomLow

            transform: Translate {
                id: bgTranslate
            }

            Image {
                id: a
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: root.showA ? 1.0 : 0.0
                onStatusChanged: if (status === Image.Ready) root._commit(a)

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
                }
            }

            Image {
                id: b
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: root.showA ? 0.0 : 1.0
                onStatusChanged: if (status === Image.Ready) root._commit(b)

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
                }
            }

            NumberAnimation {
                id: zoomAnim
                target: motion
                property: "scale"
                to: root.zoomHigh
                duration: Theme.durZoom
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                id: driftXAnim
                target: bgTranslate
                property: "x"
                to: root.driftRangeX
                duration: Theme.durDriftX
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                id: driftYAnim
                target: bgTranslate
                property: "y"
                to: root.driftRangeY
                duration: Theme.durDriftY
                easing.type: Easing.OutCubic
            }
        }
    }

    ShaderEffectSource {
        id: motionTexture
        anchors.fill: parent
        sourceItem: motionSource
        hideSource: true
    }

    FastBlur {
        anchors.fill: parent
        source: motionTexture
        radius: Math.min(64, Theme.dp(root.blurRadius))
        transparentBorder: true
    }
}
