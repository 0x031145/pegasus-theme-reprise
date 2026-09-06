import QtQuick 2.15
import "../core"
import "../sound"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    readonly property var currentGame: grid.currentIndex >= 0 && grid.count > 0
                                       ? activeCollection.games.get(grid.currentIndex) : null
    readonly property bool ownsBackdrop: false
    readonly property real backdropBlur: 45
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0.84
    readonly property real scrimMid: 0.90
    readonly property real scrimBottom: 0.98
    readonly property Item focusedArtItem: grid.focusedArtItem
    readonly property Item menuAnchor: page.spineFocused ? null : grid.focusedArtItem

    readonly property var hints: [
        { glyph: "A", label: "Launch" },
        { glyph: "X", label: "Details" },
        { glyph: "dpad", label: "Switch collection" },
        { glyph: "LB RB", label: "Tabs" }
    ]

    property int collectionIndex: 0
    property bool spineFocused: false
    readonly property var activeCollection: api.collections.get(collectionIndex)

    property string collectionSummary: ""

    readonly property int columns: 7
    readonly property real gap: Theme.dp(22)
    readonly property real spineWidth: Theme.dp(470)
    readonly property real panePad: Theme.dp(44)
    readonly property real gridMargin: panePad - gap / 2
    readonly property real cellWidth: (width - spineWidth - Theme.dp(80) - gridMargin * 2) / columns

    function stepCollection(step) {
        var next = Math.max(0, Math.min(api.collections.count - 1, collectionIndex + step));
        if (next === collectionIndex) {
            Sound.edge();
            return;
        }
        collectionIndex = next;
        Sound.collection();
    }

    function refreshSummary() {
        var games = activeCollection ? activeCollection.games : null;
        if (!games) {
            collectionSummary = "";
            return;
        }
        var seconds = 0, played = 0;
        for (var i = 0; i < games.count; i++) {
            var g = games.get(i);
            seconds += g.playTime;
            if (g.playTime > 0)
                played++;
        }
        collectionSummary = Format.totalPlayTime(seconds) + " across " + played + " of " + games.count;
    }

    Component.onCompleted: {
        if (api.memory.has("collectionIndex"))
            collectionIndex = Math.min(api.memory.get("collectionIndex"), api.collections.count - 1);
        refreshSummary();
    }

    onCollectionIndexChanged: {
        api.memory.set("collectionIndex", collectionIndex);
        grid.currentIndex = 0;
        grid.contentY = 0;
        refreshSummary();
    }

    Keys.onUpPressed: Sound.edge()

    Item {
        id: spine

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: page.spineWidth

        CapsLabel {
            id: spineLabel
            anchors.top: parent.top
            anchors.topMargin: Theme.dp(40)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(80)
            text: "COLLECTIONS"
        }

        Column {
            anchors.top: spineLabel.bottom
            anchors.topMargin: Theme.dp(32)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(80)
            anchors.right: parent.right
            spacing: Theme.dp(2)

            Repeater {
                model: api.collections

                Item {
                    readonly property bool selected: index === page.collectionIndex

                    width: parent.width
                    height: nameText.height + Theme.dp(selected ? 34 : 30)

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: Theme.dp(selected ? 4 : 3)
                        color: selected ? Theme.text : "transparent"
                    }

                    Text {
                        id: nameText
                        anchors.left: parent.left
                        anchors.leftMargin: Theme.dp(26)
                        anchors.verticalCenter: parent.verticalCenter
                        text: model.name
                        color: selected ? Theme.text : Theme.textTab
                        font.family: Theme.sans
                        font.weight: selected ? Font.Bold : Font.Medium
                        font.pixelSize: Theme.dp(selected ? 40 : 29)

                        Behavior on font.pixelSize {
                            NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutQuint }
                        }
                        Behavior on color {
                            ColorAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                        }
                    }

                    Text {
                        anchors.left: nameText.right
                        anchors.leftMargin: Theme.dp(16)
                        anchors.baseline: nameText.baseline
                        text: model.games.count
                        color: selected ? Theme.textTab : Theme.textFaint
                        font.family: Theme.sans
                        font.pixelSize: Theme.dp(selected ? 24 : 22)
                    }
                }
            }
        }

        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(40)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(80)
            spacing: Theme.dp(10)

            CapsLabel {
                text: "THIS COLLECTION"
            }
            Text {
                text: page.collectionSummary
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Medium
                font.pixelSize: Theme.dp(29)
            }
        }
    }

    Item {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: spine.right
        anchors.right: parent.right
        anchors.rightMargin: Theme.dp(80)

        CoverGrid {
            id: grid

            anchors.top: parent.top
            anchors.bottom: focusedBlock.top
            anchors.bottomMargin: Theme.dp(30) - grid.inset
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: page.gridMargin - grid.inset

            focus: true
            model: page.activeCollection ? page.activeCollection.games : null
            columns: page.columns
            gap: page.gap
            cellWidth: page.cellWidth
            selectionActive: !page.spineFocused
            escapesLeft: true

            topMargin: Math.max(inset, (height - contentHeight) / 2)

            Keys.onPressed: {
                if (event.key === Qt.Key_Left && !page.spineFocused) {
                    event.accepted = true;
                    Sound.panel();
                    page.spineFocused = true;
                    return;
                }
                if (page.spineFocused) {
                    if (event.key === Qt.Key_Right) {
                        event.accepted = true;
                        Sound.panel();
                        page.spineFocused = false;
                        return;
                    }
                    if (event.key === Qt.Key_Up || event.key === Qt.Key_Down) {
                        event.accepted = true;
                        page.stepCollection(event.key === Qt.Key_Up ? -1 : 1);
                        return;
                    }
                    if (api.keys.isCancel(event)) {
                        event.accepted = true;
                        Sound.cancel();
                        page.spineFocused = false;
                        return;
                    }
                    if (event.key === Qt.Key_Left)
                        Sound.edge();
                    event.accepted = !api.keys.isAccept(event) && !api.keys.isDetails(event)
                                     && !api.keys.isPrevPage(event) && !api.keys.isNextPage(event);
                }
            }
        }

        Item {
            id: focusedBlock

            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(30)
            anchors.left: parent.left
            anchors.leftMargin: page.panePad
            anchors.right: parent.right
            height: blockTitle.height + Theme.dp(12) + blockMeta.height

            Text {
                id: blockTitle
                anchors.left: parent.left
                anchors.right: parent.right
                text: page.currentGame ? page.currentGame.title : ""
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Bold
                font.pixelSize: Theme.dp(46)
                elide: Text.ElideRight
            }

            GameMetaLine {
                id: blockMeta
                anchors.top: blockTitle.bottom
                anchors.topMargin: Theme.dp(12)
                anchors.left: parent.left
                game: page.currentGame
                showCollection: false
            }
        }
    }
}
