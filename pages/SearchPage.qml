import QtQuick 2.15
import SortFilterProxyModel 0.2
import "../core"
import "../sound"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    readonly property var currentGame: results.currentIndex >= 0 && matches.count > 0
                                       ? matches.get(results.currentIndex).modelData : null
    readonly property bool ownsBackdrop: false
    readonly property real backdropBlur: 18
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0.86
    readonly property real scrimMid: 0.92
    readonly property real scrimBottom: 0.98
    readonly property Item focusedArtItem: results.currentItem ? results.currentItem.artItem : null
    // The whole row, so the menu lands in the pane beside it rather than over the title.
    readonly property Item menuAnchor: keyboardOpen ? null : results.currentItem

    readonly property var hints: keyboardOpen
        ? [ { glyph: "A", label: "Type" },
            { glyph: "X", label: "Backspace" },
            { glyph: "Y", label: "Go to results" },
            { glyph: "B", label: "Close keyboard" },
            { glyph: "LB RB", label: "Tabs" } ]
        : [ { glyph: "A", label: "Launch" },
            { glyph: "X", label: "Details" },
            { glyph: "Y", label: "Keyboard" },
            { glyph: "LB RB", label: "Tabs" } ]

    property string query: ""
    property bool keyboardOpen: true

    readonly property real paneWidth: Theme.dp(660)

    SortFilterProxyModel {
        id: matches
        sourceModel: api.allGames
        filters: RegExpFilter {
            roleName: "title"
            pattern: page.query
            caseSensitivity: Qt.CaseInsensitive
        }
        sorters: RoleSorter { roleName: "lastPlayed"; sortOrder: Qt.DescendingOrder }
    }

    onQueryChanged: {
        results.currentIndex = 0;
        results.contentY = 0;
    }

    Rectangle {
        id: leftPane

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        width: page.paneWidth
        color: Qt.rgba(0, 0, 0, 0.30)

        Rectangle {
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            color: Qt.rgba(1, 1, 1, 0.07)
        }

        Item {
            id: field

            anchors.top: parent.top
            anchors.topMargin: Theme.dp(40)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(56)
            anchors.right: parent.right
            anchors.rightMargin: Theme.dp(36)
            height: Theme.dp(74)

            Rectangle {
                anchors.fill: parent
                radius: Theme.dp(16)
                color: Theme.surface
            }

            Loader {
                anchors.fill: parent
                active: page.keyboardOpen
                sourceComponent: FocusRing { cornerRadius: Theme.dp(16) }
            }

            Canvas {
                id: magnifier
                anchors.left: parent.left
                anchors.leftMargin: Theme.dp(26)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.dp(26)
                height: Theme.dp(26)

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    var s = width / 24;
                    ctx.strokeStyle = "#f2f3f5";
                    ctx.lineWidth = 2 * s;
                    ctx.lineCap = "round";
                    ctx.beginPath();
                    ctx.arc(11 * s, 11 * s, 7 * s, 0, Math.PI * 2);
                    ctx.stroke();
                    ctx.beginPath();
                    ctx.moveTo(16.5 * s, 16.5 * s);
                    ctx.lineTo(21 * s, 21 * s);
                    ctx.stroke();
                }
            }

            Text {
                id: queryText
                anchors.left: magnifier.right
                anchors.leftMargin: Theme.dp(16)
                anchors.verticalCenter: parent.verticalCenter
                text: page.query
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Medium
                font.pixelSize: Theme.dp(27)
            }

            Text {
                visible: page.query === ""
                anchors.left: magnifier.right
                anchors.leftMargin: Theme.dp(16)
                anchors.verticalCenter: parent.verticalCenter
                text: "Search"
                color: Theme.textMuted
                font.family: Theme.sans
                font.weight: Font.Medium
                font.pixelSize: Theme.dp(27)
            }

            Rectangle {
                anchors.left: queryText.right
                anchors.leftMargin: Theme.dp(16)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.dp(3)
                height: Theme.dp(30)
                color: Theme.text
                visible: page.keyboardOpen && caretBlink.on
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: Theme.dp(26)
                anchors.verticalCenter: parent.verticalCenter
                text: matches.count + " of " + api.allGames.count
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: Theme.dp(21)
            }
        }

        Timer {
            id: caretBlink
            property bool on: true

            interval: 560
            running: page.keyboardOpen
            repeat: true
            onTriggered: on = !on
        }

        Text {
            anchors.top: field.bottom
            anchors.topMargin: Theme.dp(40)
            anchors.left: field.left
            visible: matches.count === 0
            text: "No games match that."
            color: Theme.textMuted
            font.family: Theme.sans
            font.pixelSize: Theme.dp(24)
        }

        ListView {
            id: results

            anchors.top: field.bottom
            anchors.topMargin: Theme.dp(24)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(56)
            anchors.right: parent.right
            anchors.rightMargin: Theme.dp(36)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: keyboard.height + Theme.dp(12)

            model: matches
            spacing: Theme.dp(6)
            interactive: false
            highlightFollowsCurrentItem: false
            clip: true

            function scrollToCurrent() {
                if (height <= 0 || contentHeight <= height)
                    return;
                var step = Theme.dp(84) + spacing;
                var top = currentIndex * step;
                var target = contentY;
                if (top < contentY)
                    target = top;
                else if (top + step > contentY + height)
                    target = top + step - height;
                contentY = Math.max(0, Math.min(target, contentHeight - height));
            }

            onCurrentIndexChanged: scrollToCurrent()

            Behavior on contentY {
                NumberAnimation { duration: Theme.durView; easing.type: Easing.OutQuint }
            }

            delegate: Item {
                id: resultRow

                readonly property bool selected: ListView.isCurrentItem
                property alias artItem: thumb

                width: results.width
                height: Theme.dp(84)

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.dp(14)
                    color: resultRow.selected ? Theme.text : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.durQuick; easing.type: Easing.OutCubic }
                    }
                }

                Rectangle {
                    id: thumb

                    anchors.left: parent.left
                    anchors.leftMargin: Theme.dp(20)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.dp(62)
                    height: Theme.dp(62)
                    radius: Theme.dp(10)
                    color: Theme.cardBase
                    clip: true

                    Image {
                        anchors.fill: parent
                        source: model.assets.tile
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        mipmap: true
                    }
                }

                Column {
                    anchors.left: thumb.right
                    anchors.leftMargin: Theme.dp(20)
                    anchors.right: timeText.left
                    anchors.rightMargin: Theme.dp(20)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: Theme.dp(4)

                    Text {
                        width: parent.width
                        text: model.title
                        color: resultRow.selected ? Theme.onLight : Theme.text
                        font.family: Theme.sans
                        font.weight: resultRow.selected ? Font.DemiBold : Font.Medium
                        font.pixelSize: Theme.dp(24)
                        elide: Text.ElideRight
                    }

                    PlatformIcon {
                        game: model.modelData
                        size: Theme.dp(20)
                        labelSize: Theme.dp(20)
                        color: resultRow.selected ? Qt.rgba(0.063, 0.067, 0.086, 0.55) : Theme.textMuted
                    }
                }

                Text {
                    id: timeText
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.dp(20)
                    anchors.verticalCenter: parent.verticalCenter
                    text: Format.playTime(model.playTime)
                    color: resultRow.selected ? Qt.rgba(0.063, 0.067, 0.086, 0.62) : Qt.rgba(0.949, 0.953, 0.961, 0.55)
                    font.family: Theme.sans
                    font.weight: resultRow.selected ? Font.Medium : Font.Normal
                    font.pixelSize: Theme.dp(22)
                }
            }
        }
    }

    Item {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: leftPane.right
        anchors.right: parent.right

        Item {
            id: stage

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: Theme.dp(500)
            clip: true

            Image {
                anchors.fill: parent
                source: page.currentGame ? page.currentGame.assets.background : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                mipmap: true
            }

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.26) }
                    GradientStop { position: 0.28; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
                    GradientStop { position: 0.82; color: Qt.rgba(0.055, 0.059, 0.075, 0.86) }
                    GradientStop { position: 1.00; color: Theme.ground }
                }
            }

            Image {
                anchors.left: parent.left
                anchors.leftMargin: Theme.dp(60)
                anchors.bottom: parent.bottom
                anchors.bottomMargin: Theme.dp(36)
                source: page.currentGame ? page.currentGame.assets.logo : ""
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                verticalAlignment: Image.AlignBottom
                asynchronous: true
                mipmap: true
                width: Theme.dp(420)
                height: Theme.dp(148)
            }
        }

        StatRow {
            anchors.top: stage.bottom
            anchors.topMargin: Theme.dp(30)
            anchors.right: parent.right
            anchors.rightMargin: Theme.dp(60)
            spacing: Theme.dp(70)
            game: page.currentGame
        }
    }

    VirtualKeyboard {
        id: keyboard

        anchors.left: parent.left
        anchors.leftMargin: Theme.dp(56)
        y: page.height - (page.keyboardOpen ? height : 0)
        opacity: page.keyboardOpen ? 1.0 : 0.0

        Behavior on y {
            NumberAnimation { duration: Theme.durDismiss; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: Theme.durDismiss; easing.type: Easing.OutCubic }
        }

        onCharEntered: {
            Sound.type();
            page.query += value;
        }
        onBackspaced: {
            Sound.backspace();
            page.query = page.query.slice(0, -1);
        }
        onCleared: {
            Sound.backspace();
            page.query = "";
        }
    }

    Keys.onPressed: {
        if (page.keyboardOpen) {
            if (api.keys.isAccept(event)) {
                event.accepted = true;
                keyboard.press();
                return;
            }
            if (api.keys.isDetails(event)) {
                event.accepted = true;
                Sound.backspace();
                page.query = page.query.slice(0, -1);
                return;
            }
            if (!event.isAutoRepeat && (api.keys.isFilters(event) || api.keys.isCancel(event))) {
                event.accepted = true;
                api.keys.isCancel(event) ? Sound.cancel() : Sound.panel();
                page.keyboardOpen = false;
                return;
            }
            var moved = null;
            if (event.key === Qt.Key_Left)  moved = keyboard.move(0, -1);
            if (event.key === Qt.Key_Right) moved = keyboard.move(0, 1);
            if (event.key === Qt.Key_Up)    moved = keyboard.move(-1, 0);
            if (event.key === Qt.Key_Down)  moved = keyboard.move(1, 0);
            if (moved !== null) {
                event.accepted = true;
                moved ? Sound.kbtick() : Sound.edge();
            }
            return;
        }

        if (!event.isAutoRepeat && api.keys.isFilters(event)) {
            event.accepted = true;
            Sound.panel();
            page.keyboardOpen = true;
            return;
        }
        if (event.key === Qt.Key_Up) {
            event.accepted = true;
            if (results.currentIndex > 0) {
                Sound.tick();
                results.decrementCurrentIndex();
            } else {
                Sound.edge();
            }
            return;
        }
        if (event.key === Qt.Key_Down) {
            event.accepted = true;
            if (results.currentIndex < results.count - 1) {
                Sound.tick();
                results.incrementCurrentIndex();
            } else {
                Sound.edge();
            }
            return;
        }
    }
}
