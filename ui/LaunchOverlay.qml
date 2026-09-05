import QtQuick 2.15
import "../core"

Item {
    id: overlay

    property var game: null
    readonly property bool running: sequence.running
    readonly property int gameTakeoverSlackMs: 1500

    // Where the flying snapshot lands: the frame's art rect, narrowed to keep
    // the source's aspect — square rail tiles and the detail page's wide hero
    // would stretch on the way in otherwise.
    property real targetX: 0
    property real targetY: 0
    property real targetWidth: 0
    property real targetHeight: 0

    signal finished()

    function fitTarget(item) {
        var aspect = item.height > 0 ? item.width / item.height : frame.artWidth / frame.artHeight;
        var h = frame.artHeight;
        var w = h * aspect;
        if (w > frame.artWidth) {
            w = frame.artWidth;
            h = w / aspect;
        }
        targetWidth = w;
        targetHeight = h;
        targetX = (overlay.width - w) / 2;
        targetY = (overlay.height - h) / 2;
    }

    function begin(targetGame, targetArt) {
        if (sequence.running)
            return;
        game = targetGame;

        frame.boxSource = targetGame.assets.boxFront;
        frame.tileSource = targetGame.assets.tile;
        frame.logoSource = targetGame.assets.logo;
        frame.title = targetGame.title;

        if (targetArt) {
            fitTarget(targetArt);
            var p = targetArt.mapToItem(overlay, 0, 0);
            snapshot.x = p.x;
            snapshot.y = p.y;
            snapshot.width = targetArt.width;
            snapshot.height = targetArt.height;
            snapshot.sourceItem = targetArt;
            snapshot.scheduleUpdate();
        }
        snapshot.visible = !!targetArt;
        snapshot.opacity = 1.0;

        sequence.start();
    }

    function reset() {
        snapshot.visible = false;
        snapshot.sourceItem = null;
        snapshot.opacity = 1.0;
        frameHolder.opacity = 0.0;
        game = null;
    }

    Item {
        id: frameHolder

        anchors.fill: parent
        opacity: 0.0
        visible: opacity > 0.001

        LaunchFrame {
            id: frame
            anchors.fill: parent
        }
    }

    ShaderEffectSource {
        id: snapshot
        live: false
        visible: false
    }

    SequentialAnimation {
        id: sequence

        ParallelAnimation {
            NumberAnimation {
                target: snapshot
                property: "x"
                to: overlay.targetX
                duration: Theme.durLaunch
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: snapshot
                property: "y"
                to: overlay.targetY
                duration: Theme.durLaunch
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: snapshot
                property: "width"
                to: overlay.targetWidth
                duration: Theme.durLaunch
                easing.type: Easing.InOutQuad
            }
            NumberAnimation {
                target: snapshot
                property: "height"
                to: overlay.targetHeight
                duration: Theme.durLaunch
                easing.type: Easing.InOutQuad
            }
        }

        // The cover only appears once the card has landed on it: crossing over
        // mid-flight would show the same art twice, in two places.
        ParallelAnimation {
            NumberAnimation {
                target: frameHolder
                property: "opacity"
                to: 1.0
                duration: Theme.durDismiss
                easing.type: Easing.OutQuad
            }
            NumberAnimation {
                target: snapshot
                property: "opacity"
                to: 0.0
                duration: Theme.durDismiss
                easing.type: Easing.InQuad
            }
        }

        // launch() blocks the event loop in Pegasus's game-start scripts, so the
        // handoff frame must be on screen before it runs.
        PauseAnimation { duration: 120 }

        ScriptAction {
            script: {
                // Armed first: a throw in launch() would otherwise strand the overlay.
                resetTimer.restart();
                if (overlay.game)
                    overlay.game.launch();
            }
        }
    }

    Timer {
        id: resetTimer
        interval: overlay.gameTakeoverSlackMs
        onTriggered: {
            overlay.reset();
            overlay.finished();
        }
    }
}
