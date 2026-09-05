import QtQuick 2.15
import "../core"

Item {
    id: overlay

    property var game: null
    readonly property bool running: sequence.running
    readonly property int gameTakeoverSlackMs: 1500

    signal finished()

    function begin(targetGame, targetArt) {
        if (sequence.running)
            return;
        game = targetGame;

        if (targetArt) {
            var p = targetArt.mapToItem(overlay, 0, 0);
            snapshot.x = p.x;
            snapshot.y = p.y;
            snapshot.width = targetArt.width;
            snapshot.height = targetArt.height;
            snapshot.sourceItem = targetArt;
            snapshot.scheduleUpdate();
        }
        snapshot.visible = !!targetArt;

        snapshot.scale = 1.0;
        sequence.start();
    }

    function reset() {
        snapshot.visible = false;
        snapshot.sourceItem = null;
        snapshot.scale = 1.0;
        game = null;
    }

    ShaderEffectSource {
        id: snapshot
        live: false
        visible: false
    }

    SequentialAnimation {
        id: sequence

        NumberAnimation {
            target: snapshot
            property: "scale"
            from: 1.0
            to: 1.35
            duration: Theme.durLaunch
            easing.type: Easing.InOutQuad
        }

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
