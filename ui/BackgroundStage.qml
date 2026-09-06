import QtQuick 2.15
import QtGraphicalEffects 1.15
import "../core"

Item {
    id: root

    property url source
    property real blurRadius: 18
    property real darkAmount: 0.0
    property bool ambientEnabled: true
    // How far the art is oversized past the frame, giving the drift room to run.
    property real overscan: 1.2
    // Overlays a height-fitted copy; the cover layer below then only fills the sides.
    property bool fitted: false

    // No overscan on the fitted layer, so every percent of zoom is height off the art.
    readonly property real fitZoom: 1.03
    readonly property real fitDriftX: Theme.dp(30)

    readonly property real zoomLow: 1.02
    readonly property real zoomHigh: 1.10

    // At the shallowest zoom the overscan still has to cover the excursion, or
    // the drift walks an edge into frame.
    readonly property real driftRangeX: Math.min(Theme.dp(48), Math.max(0, (overscan * zoomLow - 1) * width / 2))
    readonly property real driftRangeY: Math.min(Theme.dp(28), Math.max(0, (overscan * zoomLow - 1) * height / 2))

    // Which of the two layers is currently the visible one.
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
        // Going back to a game the hidden layer still holds changes nothing,
        // so no statusChanged arrives to commit the crossfade.
        if (incoming.status === Image.Ready)
            _commit(incoming);
    }

    function _commit(layer) {
        if (layer.source != pending || pending == "")
            return;
        // The incoming layer is the hidden one; flip only once it has decoded,
        // so a slow disk never shows a half-painted crossfade.
        if ((showA && layer === b) || (!showA && layer === a))
            showA = !showA;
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
            width: parent.width * root.overscan
            height: parent.height * root.overscan
            scale: root.zoomLow

            transform: Translate {
                id: bgTranslate
                x: -root.driftRangeX
                y: -root.driftRangeY
            }

            Image {
                id: a
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
                smooth: true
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
                cache: true
                smooth: true
                opacity: root.showA ? 0.0 : 1.0
                onStatusChanged: if (status === Image.Ready) root._commit(b)

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
                }
            }

            // Three loops on coprime-ish periods, so the pair never resynchronises
            // into an obvious cycle. InOutQuad, because an eased-out leg stops dead
            // at the turnaround and reads as a stutter.
            SequentialAnimation {
                running: root.ambientEnabled
                // Off-screen it stops ticking; paused rather than stopped keeps the phase.
                paused: running && !root.visible
                loops: Animation.Infinite

                NumberAnimation {
                    target: motion; property: "scale"
                    from: root.zoomLow; to: root.zoomHigh
                    duration: Theme.durZoom; easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: motion; property: "scale"
                    from: root.zoomHigh; to: root.zoomLow
                    duration: Theme.durZoom; easing.type: Easing.InOutQuad
                }
            }

            SequentialAnimation {
                running: root.ambientEnabled
                // Off-screen it stops ticking; paused rather than stopped keeps the phase.
                paused: running && !root.visible
                loops: Animation.Infinite

                NumberAnimation {
                    target: bgTranslate; property: "x"
                    from: -root.driftRangeX; to: root.driftRangeX
                    duration: Theme.durDriftX; easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: bgTranslate; property: "x"
                    from: root.driftRangeX; to: -root.driftRangeX
                    duration: Theme.durDriftX; easing.type: Easing.InOutQuad
                }
            }

            SequentialAnimation {
                running: root.ambientEnabled
                // Off-screen it stops ticking; paused rather than stopped keeps the phase.
                paused: running && !root.visible
                loops: Animation.Infinite

                NumberAnimation {
                    target: bgTranslate; property: "y"
                    from: -root.driftRangeY; to: root.driftRangeY
                    duration: Theme.durDriftY; easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: bgTranslate; property: "y"
                    from: root.driftRangeY; to: -root.driftRangeY
                    duration: Theme.durDriftY; easing.type: Easing.InOutQuad
                }
            }
        }

        Item {
            id: fitMotion

            anchors.fill: parent
            visible: root.fitted

            transform: Translate { id: fitTranslate; x: -root.fitDriftX }

            Repeater {
                model: [a, b]

                Image {
                    anchors.fill: parent
                    source: modelData.source
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    // Mirrors the cover layer's already-animated crossfade.
                    opacity: modelData.opacity
                }
            }

            SequentialAnimation {
                running: root.ambientEnabled && root.fitted
                paused: running && !root.visible
                loops: Animation.Infinite

                NumberAnimation {
                    target: fitMotion; property: "scale"
                    from: 1.0; to: root.fitZoom
                    duration: Theme.durZoom; easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: fitMotion; property: "scale"
                    from: root.fitZoom; to: 1.0
                    duration: Theme.durZoom; easing.type: Easing.InOutQuad
                }
            }

            SequentialAnimation {
                running: root.ambientEnabled && root.fitted
                paused: running && !root.visible
                loops: Animation.Infinite

                NumberAnimation {
                    target: fitTranslate; property: "x"
                    from: -root.fitDriftX; to: root.fitDriftX
                    duration: Theme.durDriftX; easing.type: Easing.InOutQuad
                }
                NumberAnimation {
                    target: fitTranslate; property: "x"
                    from: root.fitDriftX; to: -root.fitDriftX
                    duration: Theme.durDriftX; easing.type: Easing.InOutQuad
                }
            }
        }
    }

    // One texture, one blur, for the whole backdrop — never one per delegate.
    ShaderEffectSource {
        id: motionTexture
        anchors.fill: parent
        sourceItem: motionSource
        live: true
        hideSource: true
    }

    FastBlur {
        anchors.fill: parent
        source: motionTexture
        radius: Math.min(64, Theme.dp(root.blurRadius))
        transparentBorder: true
    }

    Rectangle {
        anchors.fill: parent
        visible: root.darkAmount > 0
        color: Qt.rgba(0.055, 0.059, 0.075, root.darkAmount)
    }
}
