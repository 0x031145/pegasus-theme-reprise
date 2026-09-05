import QtQuick 2.15
import QtQuick.Window 2.15
import "../core"
import "../ui"

// Runs as its own process, launched from Pegasus's `game-start` script: it holds
// the screen from the moment Pegasus tears its window down until the game maps
// one, and again on the way back. Its first frame is LaunchFrame, which is also
// what the theme's launch animation ends on, so the handover is invisible.
Window {
    id: win

    // The watcher script finds the window by this title.
    title: "pegasus-launch-splash"
    visible: true
    visibility: Window.FullScreen
    color: Theme.ground

    // box, tile, logo, title — passed after `--`, so read from the tail.
    readonly property var argv: Qt.application.arguments
    function arg(i) {
        var at = argv.length - 4 + i;
        return at >= 0 && at < argv.length ? argv[at] : "";
    }
    function url(path) { return path === "" ? "" : "file://" + path; }

    // The launcher script blocks until this line appears: the game process must
    // not start before the splash has actually painted, or the frontend's last
    // frame is torn down with nothing behind it.
    property bool announced: false
    onFrameSwapped: {
        if (!announced) {
            announced = true;
            console.log("SPLASH-READY");
        }
    }

    Binding {
        target: Theme
        property: "vscale"
        value: win.height / 1080
    }

    Item {
        id: content

        anchors.fill: parent

        LaunchFrame {
            id: frame

            anchors.fill: parent
            boxSource: win.url(win.arg(0))
            tileSource: win.url(win.arg(1))
            logoSource: win.url(win.arg(2))
            title: win.arg(3)

            // Starts at 1.0: the theme's last frame and this one must match exactly.
            SequentialAnimation on scale {
                running: true
                loops: Animation.Infinite
                NumberAnimation { from: 1.0; to: 1.015; duration: 3200; easing.type: Easing.InOutSine }
                NumberAnimation { from: 1.015; to: 1.0; duration: 3200; easing.type: Easing.InOutSine }
            }
        }

        CapsLabel {
            id: loading

            anchors.horizontalCenter: parent.horizontalCenter
            y: frame.artY + frame.artHeight + Theme.dp(46)
            text: "Loading"
            size: Theme.dp(20)

            opacity: 0.0

            NumberAnimation on opacity {
                to: 1.0
                duration: Theme.durScene
                easing.type: Easing.OutCubic
            }

            SequentialAnimation on color {
                running: true
                loops: Animation.Infinite
                ColorAnimation { from: Theme.textMuted; to: Theme.textHint; duration: 900; easing.type: Easing.InOutSine }
                ColorAnimation { from: Theme.textHint; to: Theme.textMuted; duration: 900; easing.type: Easing.InOutSine }
            }
        }
    }
}
