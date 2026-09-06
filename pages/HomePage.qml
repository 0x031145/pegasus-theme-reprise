import QtQuick 2.15
import SortFilterProxyModel 0.2
import "../core"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    signal detailRequested(var game)

    readonly property var currentGame: recent.count > 0 && rail.currentIndex >= 0
                                       ? recent.get(rail.currentIndex).modelData : null
    // The hero lives in the band here, so the shell's full-window stage stands down.
    readonly property bool ownsBackdrop: true
    readonly property real backdropBlur: 10
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0
    readonly property real scrimMid: 0
    readonly property real scrimBottom: 0
    readonly property Item focusedArtItem: rail.currentItem ? rail.currentItem.artItem : null

    readonly property var hints: heroActions.activeFocus
        ? [ { glyph: "A", label: heroActions.index === 0 ? playLabel : "Details" },
            { glyph: "B", label: "Back to games" },
            { glyph: "dpad", label: "Navigate" },
            { glyph: "LB RB", label: "Tabs" } ]
        : [ { glyph: "A", label: playLabel },
            { glyph: "X", label: "Details" },
            { glyph: "LB RB", label: "Tabs" },
            { glyph: "dpad", label: "Navigate" } ]

    readonly property string playLabel: currentGame && currentGame.playTime > 0 ? "Continue" : "Play"

    readonly property real bandHeight: Theme.dp(610)
    readonly property real railGapTop: Theme.dp(28)
    // Cards are authored at 240 and scaled to 176 when idle, but the slot is the
    // idle size — the focused card overhangs it and its neighbours step aside,
    // which is what keeps every gap at 24 whatever has focus.
    readonly property real cellSize: Theme.dp(240)
    readonly property real slotSize: Theme.dp(176)
    readonly property real railGap: Theme.dp(24)
    readonly property real spread: (cellSize - slotSize) / 2
    readonly property real idleScale: 176 / 240

    SortFilterProxyModel {
        id: recent
        sourceModel: api.allGames
        // An unplayed game has no lastPlayed, which sorts to the top descending.
        filters: ValueFilter { roleName: "playCount"; value: 0; inverted: true }
        sorters: RoleSorter { roleName: "lastPlayed"; sortOrder: Qt.DescendingOrder }
    }

    Repeater {
        id: logoPrefetch
        model: 5

        Image {
            // By residue, so a slot keeps its logo across a step and never has a
            // decode in flight handed to another slot.
            readonly property int base: rail.currentIndex - 2
            readonly property int at: base + (((index - base) % 5) + 5) % 5
            source: at >= 0 && at < recent.count ? recent.get(at).modelData.assets.logo : ""
            asynchronous: true
            visible: false
            // Must match HeroLogo's: sourceSize is part of the cache key.
            sourceSize.width: Theme.dp(480)
            sourceSize.height: Theme.dp(150)
        }
    }

    Item {
        id: band

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: page.bandHeight
        clip: true

        BackgroundStage {
            anchors.fill: parent
            source: page.currentGame ? page.currentGame.assets.background : ""
            blurRadius: page.backdropBlur
            // Only the sides show under the fitted layer, so less overscan is needed.
            overscan: 1.05
            fitted: true
        }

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
                GradientStop { position: 0.000; color: Qt.rgba(0.055, 0.059, 0.075, 0.42) }
                GradientStop { position: 0.260; color: Qt.rgba(0.055, 0.059, 0.075, 0.00) }
                GradientStop { position: 0.820; color: Qt.rgba(0.055, 0.059, 0.075, 0.55) }
                GradientStop { position: 1.000; color: Theme.ground }
            }
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(56)
            width: Theme.dp(900)
            height: heroActions.y + heroActions.height

            opacity: page.currentGame ? 1.0 : 0.0

            Behavior on opacity {
                NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
            }

            HeroLogo {
                id: heroLogo
                game: page.currentGame
                titleWidth: parent.width
            }

            GameMetaLine {
                id: heroMeta
                anchors.top: heroLogo.bottom
                anchors.topMargin: Theme.dp(28)
                game: page.currentGame
                showYear: false
            }

            FocusScope {
                id: heroActions

                anchors.top: heroMeta.bottom
                anchors.topMargin: Theme.dp(34)
                width: buttons.width
                height: buttons.height

                property int index: 0

                Row {
                    id: buttons
                    spacing: Theme.dp(20)

                    PillButton {
                        label: page.playLabel
                        focused: heroActions.activeFocus && heroActions.index === 0
                        dimmed: heroActions.activeFocus && heroActions.index !== 0
                    }

                    PillButton {
                        ghost: true
                        label: "Details"
                        focused: heroActions.activeFocus && heroActions.index === 1
                        dimmed: heroActions.activeFocus && heroActions.index !== 1
                    }
                }

                Keys.onLeftPressed: heroActions.index = Math.max(0, heroActions.index - 1)
                Keys.onRightPressed: heroActions.index = Math.min(1, heroActions.index + 1)
                Keys.onDownPressed: rail.forceActiveFocus()

                Keys.onPressed: {
                    if (api.keys.isAccept(event) && heroActions.index === 1) {
                        event.accepted = true;
                        page.detailRequested(page.currentGame);
                        return;
                    }
                    if (api.keys.isCancel(event)) {
                        event.accepted = true;
                        rail.forceActiveFocus();
                        return;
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

        ListView {
            id: rail

            anchors.top: parent.top
            anchors.topMargin: page.railGapTop
            anchors.left: parent.left
            anchors.right: parent.right
            // The focused card overhangs its slot by `spread` at both ends. Absorbing
            // the left overhang into the margin keeps contentX >= 0, which a
            // ListView will honour; a header moves originX negative and the view
            // then refuses to scroll the whole way to it.
            anchors.leftMargin: Theme.dp(90) + page.spread
            anchors.rightMargin: Theme.dp(90) - page.spread
            height: page.cellSize

            focus: true
            orientation: ListView.Horizontal
            model: recent
            spacing: page.railGap
            interactive: false
            // interactive:false would otherwise take arrow-key navigation with it.
            keyNavigationEnabled: true
            // The default overshoot fixup fights the contentX Behavior and settles
            // short of originX, leaving the first card misaligned.
            boundsBehavior: Flickable.StopAtBounds
            highlightFollowsCurrentItem: false
            cacheBuffer: page.cellSize * 3

            readonly property real pitch: page.slotSize + page.railGap

            // Only the right overhang needs content of its own; a footer extends
            // contentWidth without disturbing originX.
            footer: Item { width: page.spread * 2 }

            function slideToCurrent() {
                if (width <= 0)
                    return;
                var target = currentIndex * pitch - page.spread - width * 0.25;
                var maxX = Math.max(0, contentWidth - width);
                contentX = Math.max(0, Math.min(target, maxX));
            }

            onCurrentIndexChanged: slideToCurrent()
            onWidthChanged: slideToCurrent()
            onCountChanged: slideToCurrent()

            Keys.onUpPressed: heroActions.forceActiveFocus()

            Behavior on contentX {
                NumberAnimation { duration: Theme.durNudge; easing.type: Easing.OutQuint }
            }

            delegate: Item {
                id: tile

                readonly property bool selected: ListView.isCurrentItem
                readonly property int delta: index - rail.currentIndex
                property alias artItem: tileArt

                width: page.slotSize
                height: page.cellSize

                CoverCard {
                    id: tileArt

                    width: page.cellSize
                    height: page.cellSize
                    anchors.bottom: parent.bottom
                    x: (parent.width - width) / 2
                       + (tile.delta === 0 ? 0 : (tile.delta < 0 ? -page.spread : page.spread))

                    artSource: model.assets.tile
                    selected: tile.selected
                    selectedScale: 1.0
                    idleScale: page.idleScale
                    focusOrigin: Item.Bottom
                    cornerRadius: Theme.dp(Theme.radiusTile)
                    showHeart: false
                    ringOpacity: rail.activeFocus ? 1.0 : Theme.ringIdle

                    Behavior on x {
                        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutQuint }
                    }
                }
            }
        }

        // The rail runs past the margin on both sides; without these it is
        // guillotined at the screen edge.
        Rectangle {
            anchors.left: parent.left
            anchors.top: rail.top
            anchors.bottom: rail.bottom
            // Stops short of where the focused ring's halo sits at either end.
            width: Theme.dp(90 - 14)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.ground }
                GradientStop { position: 1.0; color: Qt.rgba(0.055, 0.059, 0.075, 0.0) }
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.top: rail.top
            anchors.bottom: rail.bottom
            width: Theme.dp(90 - 14)
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(0.055, 0.059, 0.075, 0.0) }
                GradientStop { position: 1.0; color: Theme.ground }
            }
        }
    }
}
