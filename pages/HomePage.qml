import QtQuick 2.15
import SortFilterProxyModel 0.2
import "../core"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    readonly property var currentGame: recent.count > 0 && rail.currentIndex >= 0
                                       ? recent.get(rail.currentIndex).modelData : null
    readonly property real backdropBlur: 11
    readonly property real chromeScrim: 1.0
    readonly property real scrimTop: 0
    readonly property real scrimMid: 0
    readonly property real scrimBottom: 0
    readonly property Item focusedArtItem: rail.currentItem ? rail.currentItem.artItem : null

    readonly property var hints: [
        { glyph: "A", label: "Continue" },
        { glyph: "X", label: "Details" },
        { glyph: "LB RB", label: "Tabs" },
        { glyph: "dpad", label: "Navigate" }
    ]

    readonly property real bandHeight: Theme.dp(560)
    readonly property real cellSize: Theme.dp(240)
    readonly property real idleScale: 176 / 240

    SortFilterProxyModel {
        id: recent
        sourceModel: api.allGames
        sorters: RoleSorter { roleName: "lastPlayed"; sortOrder: Qt.DescendingOrder }
    }

    Item {
        id: band

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: page.bandHeight
        clip: true

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.92) }
                GradientStop { position: 0.38; color: Qt.rgba(0.055, 0.059, 0.075, 0.66) }
                GradientStop { position: 0.74; color: Qt.rgba(0.055, 0.059, 0.075, 0.10) }
                GradientStop { position: 1.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, 0.42) }
                GradientStop { position: 0.26; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
                GradientStop { position: 0.82; color: Qt.rgba(0.055, 0.059, 0.075, 0.55) }
                GradientStop { position: 1.00; color: Theme.ground }
            }
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(56)
            width: Theme.dp(900)
            height: heroButtons.y + heroButtons.height

            opacity: page.currentGame ? 1.0 : 0.0

            Behavior on opacity {
                NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
            }

            Image {
                id: heroLogo
                source: page.currentGame ? page.currentGame.assets.logo : ""
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                mipmap: true
                width: Theme.dp(480)
                height: Theme.dp(150)
                horizontalAlignment: Image.AlignLeft
                verticalAlignment: Image.AlignBottom
                visible: status === Image.Ready
            }

            Text {
                id: heroTitle
                visible: heroLogo.status !== Image.Ready
                anchors.top: parent.top
                text: page.currentGame ? page.currentGame.title : ""
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Bold
                font.pixelSize: Theme.dp(58)
                width: parent.width
                elide: Text.ElideRight
            }

            Row {
                id: heroMeta
                anchors.top: heroLogo.visible ? heroLogo.bottom : heroTitle.bottom
                anchors.topMargin: Theme.dp(28)
                spacing: Theme.dp(18)

                Text {
                    id: heroCollection
                    text: page.currentGame && page.currentGame.collections.count > 0
                          ? page.currentGame.collections.get(0).name : ""
                    color: Theme.textSecondary
                    font.family: Theme.sans
                    font.pixelSize: Theme.dp(24)
                }
                Rectangle {
                    visible: heroPlay.text !== ""
                    width: Theme.dp(5); height: Theme.dp(5); radius: width / 2
                    color: Theme.textFaint
                    anchors.verticalCenter: heroCollection.verticalCenter
                }
                Text {
                    id: heroPlay
                    visible: text !== ""
                    text: page.currentGame ? Format.playTime(page.currentGame.playTime) : ""
                    color: Theme.text
                    font.family: Theme.sans
                    font.pixelSize: Theme.dp(24)
                }
                Rectangle {
                    width: Theme.dp(5); height: Theme.dp(5); radius: width / 2
                    color: Theme.textFaint
                    anchors.verticalCenter: heroCollection.verticalCenter
                }
                Text {
                    text: page.currentGame ? Format.lastPlayed(page.currentGame.lastPlayed) : ""
                    color: Theme.textSecondary
                    font.family: Theme.sans
                    font.pixelSize: Theme.dp(24)
                }
            }

            Row {
                id: heroButtons
                anchors.top: heroMeta.bottom
                anchors.topMargin: Theme.dp(34)
                spacing: Theme.dp(20)

                PlayButton {
                    label: page.currentGame && page.currentGame.playTime > 0 ? "Continue" : "Play"
                }

                Rectangle {
                    height: Theme.dp(78)
                    width: detailsLabel.width + Theme.dp(76)
                    radius: height / 2
                    color: Theme.surface
                    border.width: Math.max(1, Theme.dp(2))
                    border.color: Theme.surfaceBorder

                    Text {
                        id: detailsLabel
                        anchors.centerIn: parent
                        text: "Details"
                        color: Theme.text
                        font.family: Theme.sans
                        font.weight: Font.Medium
                        font.pixelSize: Theme.dp(25)
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.top: band.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        color: Theme.ground

        Row {
            id: railHeader
            anchors.top: parent.top
            anchors.topMargin: Theme.dp(22)
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            spacing: Theme.dp(16)

            Text {
                id: railLabel
                text: "Recently played"
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.DemiBold
                font.pixelSize: Theme.dp(27)
            }
            Text {
                text: (rail.currentIndex + 1) + " / " + recent.count
                color: Theme.textMuted
                font.family: Theme.sans
                font.pixelSize: Theme.dp(22)
                anchors.baseline: railLabel.baseline
            }
        }

        ListView {
            id: rail

            anchors.top: railHeader.bottom
            anchors.topMargin: Theme.dp(22)
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: Theme.dp(90)
            anchors.rightMargin: Theme.dp(90)
            height: page.cellSize

            focus: true
            orientation: ListView.Horizontal
            model: recent
            spacing: Theme.dp(24)
            interactive: false
            // interactive:false would otherwise take arrow-key navigation with it.
            keyNavigationEnabled: true
            highlightFollowsCurrentItem: false
            cacheBuffer: page.cellSize * 2

            function slideToCurrent() {
                if (width <= 0)
                    return;
                var step = page.cellSize + spacing;
                var target = currentIndex * step - (width - page.cellSize) / 3;
                var maxX = Math.max(0, contentWidth - width);
                contentX = Math.max(0, Math.min(target, maxX));
            }

            onCurrentIndexChanged: slideToCurrent()
            onWidthChanged: slideToCurrent()
            onCountChanged: slideToCurrent()

            Behavior on contentX {
                NumberAnimation { duration: Theme.durView; easing.type: Easing.OutQuint }
            }

            delegate: Item {
                id: tile

                readonly property bool selected: ListView.isCurrentItem
                property alias artItem: tileArt

                width: page.cellSize
                height: page.cellSize

                CoverCard {
                    id: tileArt
                    anchors.centerIn: parent
                    width: page.cellSize
                    height: page.cellSize
                    artSource: model.assets.tile
                    selected: tile.selected
                    selectedScale: 1.0
                    idleScale: page.idleScale
                    cornerRadius: Theme.dp(Theme.radiusTile)
                    showHeart: false
                }
            }
        }
    }
}
