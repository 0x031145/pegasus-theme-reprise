pragma Singleton
import QtQuick 2.15
import QtMultimedia 5.15

QtObject {
    id: s

    property bool enabled: true
    // The shot probe sets this to log what fires; playback needs a sound server it lacks.
    property var trace: null

    readonly property SoundEffect fxTick: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/tick.wav") }
    readonly property SoundEffect fxKbTick: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/kbtick.wav") }
    readonly property SoundEffect fxPanel: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/panel.wav") }
    readonly property SoundEffect fxSpace: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/space.wav") }
    readonly property SoundEffect fxEnter: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/enter.wav") }
    readonly property SoundEffect fxCancel: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/cancel.wav") }
    readonly property SoundEffect fxEdge: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/edge.wav") }
    readonly property SoundEffect fxCollection: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/collection.wav") }
    readonly property SoundEffect fxSort: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/sort.wav") }
    readonly property SoundEffect fxFavouriteOn: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/favourite-on.wav") }
    readonly property SoundEffect fxFavouriteOff: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/favourite-off.wav") }
    readonly property SoundEffect fxLaunch: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/launch.wav") }
    readonly property SoundEffect fxType: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/type.wav") }
    readonly property SoundEffect fxBackspace: SoundEffect { source: Qt.resolvedUrl("../assets/sounds/backspace.wav") }

    readonly property var lastPlayed: ({})

    function play(name, fx) {
        var now = Date.now();
        if (now - (lastPlayed[name] || 0) < 15)
            return;
        lastPlayed[name] = now;
        if (trace)
            trace(name);
        if (enabled && fx.status === SoundEffect.Ready)
            fx.play();
    }

    // Referencing the singleton is what loads the files; call this at startup.
    function preload() {}

    function tick() { play("tick", fxTick) }
    function kbtick() { play("kbtick", fxKbTick) }
    function panel() { play("panel", fxPanel) }
    function space() { play("space", fxSpace) }
    function enter() { play("enter", fxEnter) }
    function cancel() { play("cancel", fxCancel) }
    function edge() { play("edge", fxEdge) }
    function collection() { play("collection", fxCollection) }
    function sort() { play("sort", fxSort) }
    function favourite(on) { on ? play("favourite-on", fxFavouriteOn) : play("favourite-off", fxFavouriteOff) }
    function launch() { play("launch", fxLaunch) }
    function type() { play("type", fxType) }
    function backspace() { play("backspace", fxBackspace) }
}
