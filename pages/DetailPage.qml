import QtQuick 2.15
import "../core"
import "../ui"

FocusScope {
    id: page

    focus: true

    property var game: null

    signal launchRequested(var game, var artItem)
    signal closeRequested()

    readonly property var screenshots: game && game.assets.screenshotList ? game.assets.screenshotList : []
    readonly property int extraShots: Math.max(0, screenshots.length - 3)

    Rectangle {
        anchors.fill: parent
        color: Theme.ground
    }

    Item {
        id: hero

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.dp(620)
        clip: true

        Image {
            id: heroArt
            anchors.fill: parent
            source: page.game ? page.game.assets.background : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            mipmap: true
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.30) }
                GradientStop { position: 0.26; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
                GradientStop { position: 0.78; color: Qt.rgba(0.055, 0.059, 0.075, 0.80) }
                GradientStop { position: 1.00; color: Theme.ground }
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.72) }
                GradientStop { position: 0.52; color: Qt.rgba(0.055, 0.059, 0.075, 0.10) }
                GradientStop { position: 1.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
            }
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(52)
            width: Theme.dp(1000)
            height: actions.y + actions.height

            Row {
                id: chips
                spacing: Theme.dp(14)

                Repeater {
                    model: page.game
                        ? [ page.game.collections.count > 0 ? page.game.collections.get(0).name : "",
                            page.game.genre,
                            page.game.players > 1 ? page.game.players + " players" : "" ].filter(Boolean)
                        : []

                    Rectangle {
                        height: Theme.dp(41)
                        width: chipText.width + Theme.dp(40)
                        radius: height / 2
                        color: Qt.rgba(1, 1, 1, 0.10)
                        border.width: 1
                        border.color: Theme.surfaceBorder

                        Text {
                            id: chipText
                            anchors.centerIn: parent
                            text: modelData
                            color: Theme.text
                            font.family: Theme.sans
                            font.weight: Font.Medium
                            font.pixelSize: Theme.dp(20)
                        }
                    }
                }
            }

            Image {
                id: heroLogo
                anchors.top: chips.bottom
                anchors.topMargin: Theme.dp(24)
                source: page.game ? page.game.assets.logo : ""
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                verticalAlignment: Image.AlignBottom
                asynchronous: true
                mipmap: true
                width: Theme.dp(460)
                height: Theme.dp(160)
                visible: status === Image.Ready
            }

            Text {
                id: heroTitle
                anchors.top: chips.bottom
                anchors.topMargin: Theme.dp(24)
                visible: !heroLogo.visible
                width: parent.width
                text: page.game ? page.game.title : ""
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Bold
                font.pixelSize: Theme.dp(58)
                elide: Text.ElideRight
            }

            Row {
                id: actions
                anchors.top: heroLogo.visible ? heroLogo.bottom : heroTitle.bottom
                anchors.topMargin: Theme.dp(34)
                spacing: Theme.dp(20)

                PlayButton { }

                Rectangle {
                    width: Theme.dp(78)
                    height: Theme.dp(78)
                    radius: width / 2
                    color: Theme.surface
                    border.width: Math.max(1, Theme.dp(2))
                    border.color: Theme.surfaceBorder

                    Canvas {
                        anchors.centerIn: parent
                        width: Theme.dp(28)
                        height: Theme.dp(28)

                        readonly property bool filled: page.game ? page.game.favorite : false
                        onFilledChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.reset();
                            var s = width / 24;
                            ctx.strokeStyle = "#f2f3f5";
                            ctx.fillStyle = "#f2f3f5";
                            ctx.lineWidth = 2 * s;
                            ctx.lineJoin = "round";
                            ctx.beginPath();
                            ctx.moveTo(12 * s, 20 * s);
                            ctx.bezierCurveTo(12 * s, 20 * s, 4.5 * s, 15.3 * s, 4.5 * s, 10.4 * s);
                            ctx.bezierCurveTo(4.5 * s, 7.2 * s, 9.2 * s, 5.4 * s, 12 * s, 7.6 * s);
                            ctx.bezierCurveTo(14.8 * s, 5.4 * s, 19.5 * s, 7.2 * s, 19.5 * s, 10.4 * s);
                            ctx.bezierCurveTo(19.5 * s, 15.3 * s, 12 * s, 20 * s, 12 * s, 20 * s);
                            ctx.closePath();
                            if (filled)
                                ctx.fill();
                            else
                                ctx.stroke();
                        }
                    }
                }
            }
        }
    }

    Item {
        anchors.top: hero.bottom
        anchors.topMargin: Theme.dp(40)
        anchors.bottom: hintBar.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.dp(90)
        anchors.rightMargin: Theme.dp(90)

        Column {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: shots.left
            anchors.rightMargin: Theme.dp(80)
            spacing: Theme.dp(30)

            StatRow {
                spacing: Theme.dp(74)
                game: page.game
            }

            Text {
                visible: text !== ""
                width: Math.min(Theme.dp(900), parent.width)
                text: page.game ? (page.game.description || page.game.summary || "") : ""
                color: Theme.textSecondary
                font.family: Theme.sans
                font.pixelSize: Theme.dp(24)
                lineHeight: 1.5
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
            }
        }

        Column {
            id: shots

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            spacing: Theme.dp(14)
            visible: page.screenshots.length > 0

            CapsLabel {
                text: "SCREENSHOTS"
                tracking: 0.11
            }

            Row {
                spacing: Theme.dp(16)

                Repeater {
                    model: Math.min(3, page.screenshots.length)

                    Rectangle {
                        width: Theme.dp(236)
                        height: Theme.dp(133)
                        radius: Theme.dp(10)
                        color: Theme.cardBase
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: page.screenshots[index]
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            mipmap: true
                        }

                        Rectangle {
                            anchors.fill: parent
                            visible: index === 2 && page.extraShots > 0
                            color: Qt.rgba(0.055, 0.059, 0.075, 0.62)

                            Text {
                                anchors.centerIn: parent
                                text: "+" + page.extraShots
                                color: Theme.text
                                font.family: Theme.sans
                                font.weight: Font.DemiBold
                                font.pixelSize: Theme.dp(24)
                            }
                        }
                    }
                }
            }
        }
    }

    HintBar {
        id: hintBar

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        sideMargin: Theme.dp(90)
        showClock: true
        hints: [
            { glyph: "A", label: "Play" },
            { glyph: "Y", label: page.game && page.game.favorite ? "Remove from favourites" : "Add to favourites" },
            { glyph: "B", label: "Back" }
        ]
    }

    Keys.onPressed: {
        if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (page.game)
                page.launchRequested(page.game, heroArt);
            return;
        }
        if (api.keys.isFilters(event)) {
            event.accepted = true;
            if (page.game)
                page.game.favorite = !page.game.favorite;
            return;
        }
        if (api.keys.isCancel(event)) {
            event.accepted = true;
            page.closeRequested();
            return;
        }
        // Menu key must reach Pegasus's own main menu.
        if (!api.keys.isMenu(event))
            event.accepted = true;
    }
}
