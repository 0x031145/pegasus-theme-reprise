import QtQuick 2.15
import "../core"
import "../sound"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    signal detailRequested(var game)
    signal tabRequested(int index)
    signal chromeRequested()
    signal focusRequested()
    signal launchRequested(var game)
    signal menuRequested(bool moved)

    // The rail holds every played game, topped up with unplayed ones to this many.
    readonly property int railFill: 12
    property var railGames: []
    // How the played games are ordered: 0 most played, 1 last played.
    readonly property var orderNames: ["Most played", "Last played"]
    property int railOrder: 0
    property int playedCount: 0
    readonly property bool standingIn: playedCount === 0

    readonly property var currentGame: rail.currentIndex >= 0 && rail.currentIndex < railGames.length
                                       ? railGames[rail.currentIndex] : null
    // The shell paints the hero art behind this band, and stands its blurred stage down.
    readonly property bool ownsBackdrop: true
    readonly property real backdropBlur: 0
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0
    readonly property real scrimMid: 0
    readonly property real scrimBottom: 0
    readonly property Item focusedArtItem: rail.currentItem ? rail.currentItem.artItem : null
    readonly property Item menuAnchor: rail.activeFocus && !tileSelected ? focusedArtItem : null
    // Read by tools/shot: the tile and the Details button consume A themselves.
    readonly property bool ownsAccept: tileSelected || (heroActions.activeFocus && heroActions.index === 1)
    // Set by the shell; the rail keeps its ring lit while the menu holds focus.
    property bool menuOpen: false

    // The Library tile sits past the last card. The rail's index stays where it
    // was, so the hero art behind the Library hero is the last game's.
    property bool tileSelected: false
    readonly property int focusIndex: tileSelected ? railGames.length : rail.currentIndex

    readonly property var hints: {
        var out = [];
        if (tileSelected) {
            out.push({ glyph: "A", label: "Open library" });
        } else {
            out.push({ glyph: "A", label: heroActions.activeFocus && heroActions.index === 1 ? "Details" : playLabel });
            if (!heroActions.activeFocus)
                out.push({ glyph: "X", label: "Details" });
            out.push({ glyph: "Y", label: favouriteLabel });
        }
        if (heroActions.activeFocus)
            out.push({ glyph: "B", label: "Back to games" });
        out.push({ glyph: "LT RT", label: "Order" });
        out.push({ glyph: "LB RB", label: "Tabs" });
        out.push({ glyph: "dpad", label: "Navigate" });
        return out;
    }

    readonly property string playLabel: currentGame && currentGame.playTime > 0 ? "Continue" : "Play"
    readonly property string favouriteLabel: currentGame && currentGame.favorite ? "Remove from favourites" : "Add to favourites"

    readonly property real bandHeight: Theme.dp(Theme.heroBand)
    readonly property real railGapTop: Theme.dp(28)
    // Cards are authored at 240 and scaled to 176 when idle, but the slot is the
    // idle size — the focused card overhangs it and its neighbours step aside,
    // which is what keeps every gap at 24 whatever has focus.
    readonly property real cellSize: Theme.dp(240)
    readonly property real slotSize: Theme.dp(176)
    readonly property real railGap: Theme.dp(24)
    readonly property real spread: (cellSize - slotSize) / 2
    readonly property real idleScale: 176 / 240

    property int libraryCount: 0
    property int librarySeconds: 0

    function refreshLibraryStats() {
        var seconds = 0;
        for (var i = 0; i < api.allGames.count; i++)
            seconds += api.allGames.get(i).playTime;
        libraryCount = api.allGames.count;
        librarySeconds = seconds;
    }

    function toggleFavourite() {
        if (!currentGame || tileSelected) {
            Sound.edge();
            return;
        }
        currentGame.favorite = !currentGame.favorite;
        Sound.favourite(currentGame.favorite);
    }

    // One step along the rail, the Library tile included: -1 left, +1 right.
    function stepRail(step) {
        if (step < 0) {
            if (tileSelected) {
                tileSelected = false;
                Sound.tick();
            } else if (rail.currentIndex > 0) {
                rail.currentIndex--;
                Sound.tick();
            } else {
                Sound.edge();
            }
            return;
        }
        if (tileSelected) {
            Sound.edge();
        } else if (rail.currentIndex >= rail.count - 1) {
            tileSelected = true;
            Sound.tick();
        } else {
            rail.currentIndex++;
            Sound.tick();
        }
    }

    // Called by the shell for the mouse's Back: B within the page, true when it was used.
    function back() {
        if (!heroActions.activeFocus)
            return false;
        Sound.cancel();
        rail.forceActiveFocus();
        return true;
    }

    function focusRail() {
        page.focusRequested();
        rail.forceActiveFocus();
    }

    // A click picks the card; true when that moved the selection.
    function pickCard(index) {
        focusRail();
        var moved = tileSelected || rail.currentIndex !== index;
        if (moved) {
            tileSelected = false;
            rail.currentIndex = index;
            Sound.tick();
        }
        return moved;
    }

    function pickTile() {
        focusRail();
        if (tileSelected)
            return false;
        tileSelected = true;
        Sound.tick();
        return true;
    }

    Component.onCompleted: {
        refreshLibraryStats();
        if (api.memory.has("homeOrder"))
            railOrder = api.memory.get("homeOrder") % orderNames.length;
        refreshRail();
    }

    function cycleOrder(step) {
        railOrder = (railOrder + step + orderNames.length) % orderNames.length;
        Sound.sort();
        api.memory.set("homeOrder", railOrder);
        // A new order starts at its top, not wherever the old selection moved to.
        tileSelected = false;
        refreshRail();
        rail.currentIndex = railGames.length > 0 ? 0 : -1;
        rail.slideToCurrent();
    }

    onTileSelectedChanged: {
        if (tileSelected)
            refreshLibraryStats();
        heroActions.index = Math.min(heroActions.index, heroActions.last);
        rail.slideToCurrent();
    }

    Keys.onPressed: {
        if (event.isAutoRepeat)
            return;
        if (api.keys.isFilters(event)) {
            event.accepted = true;
            toggleFavourite();
            return;
        }
        // Pegasus turns every trigger axis sample into a fresh press, so a
        // squeeze arrives as a burst of them and only its release is single.
        if (api.keys.isPageUp(event) || api.keys.isPageDown(event))
            event.accepted = true;
    }

    Keys.onReleased: {
        if (event.isAutoRepeat)
            return;
        if (api.keys.isPageUp(event) || api.keys.isPageDown(event)) {
            event.accepted = true;
            cycleOrder(api.keys.isPageUp(event) ? -1 : 1);
        }
    }

    Connections {
        target: api.allGames
        function onCountChanged() { page.refreshRail(); }
    }

    // Play time changes while a game runs; Pegasus is back in front once it ends.
    Connections {
        target: Qt.application
        function onStateChanged() {
            if (Qt.application.state === Qt.ApplicationActive)
                page.refreshRail();
        }
    }

    // A plain list, rebuilt when the games or their play times change, rather than
    // a live sorted proxy: a re-sort while the cards are still being built (play
    // times load after the games) left the rail without its current card.
    function rankRail() {
        var playedGames = [];
        var unplayed = [];
        for (var i = 0; i < api.allGames.count; i++) {
            var game = api.allGames.get(i);
            (game.playCount > 0 ? playedGames : unplayed).push(game);
        }
        // Most played: by play time, ties by the last played. Last played: the
        // other way round.
        var byTime = function(a, b) { return b.playTime - a.playTime; };
        var byLast = function(a, b) { return b.lastPlayed - a.lastPlayed; };
        var first = railOrder === 0 ? byTime : byLast;
        var second = railOrder === 0 ? byLast : byTime;
        playedGames.sort(function(a, b) { return first(a, b) || second(a, b); });
        // Pegasus exposes no date added; releaseYear is the closest "what is new".
        unplayed.sort(function(a, b) { return b.releaseYear - a.releaseYear; });
        return playedGames.concat(unplayed.slice(0, Math.max(0, railFill - playedGames.length)));
    }

    function refreshRail() {
        var next = rankRail();
        var unchanged = next.length === railGames.length && next.every(function(game, i) {
            return game === railGames[i];
        });
        playedCount = next.filter(function(game) { return game.playCount > 0; }).length;
        if (unchanged)
            return;
        // The selection stays on its game wherever the game moved to.
        var keep = currentGame;
        railGames = next;
        var at = keep ? next.indexOf(keep) : -1;
        rail.currentIndex = at >= 0 ? at : (next.length > 0 ? 0 : -1);
        rail.slideToCurrent();
    }

    Repeater {
        id: logoPrefetch
        model: 5

        Image {
            // By residue, so a slot keeps its logo across a step and never has a
            // decode in flight handed to another slot.
            readonly property int base: rail.currentIndex - 2
            readonly property int at: base + (((index - base) % 5) + 5) % 5
            source: at >= 0 && at < page.railGames.length ? page.railGames[at].assets.logo : ""
            asynchronous: true
            visible: false
            // Must match HeroLogo's: sourceSize is part of the cache key.
            sourceSize.width: Theme.dp(480)
            sourceSize.height: Theme.dp(150)
        }
    }

    // Under everything else, so the order chip's own wheel comes first over it;
    // nothing else on the page takes the wheel, so elsewhere it reaches this.
    WheelSteps {
        anchors.fill: parent
        onStepped: {
            page.focusRail();
            page.stepRail(step);
        }
    }

    Item {
        id: band

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: page.bandHeight

        // Level with the hero buttons: the pills are 78 high, the chip 45.
        Chip {
            anchors.right: parent.right
            anchors.rightMargin: Theme.dp(90)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(56) + Theme.dp(78 - 45) / 2
            label: page.orderNames[page.railOrder]
            baseColor: Qt.rgba(0.055, 0.059, 0.075, 0.6)
            showSortIcon: true
            onClicked: page.cycleOrder(1)
            onStepped: page.cycleOrder(step)
        }

        Item {
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.dp(56)
            width: Theme.dp(900)
            height: heroActions.y + heroActions.height

            opacity: page.currentGame || page.tileSelected ? 1.0 : 0.0

            Behavior on opacity {
                NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
            }

            HeroLogo {
                id: heroLogo
                game: page.currentGame
                titleWidth: parent.width
                opacity: page.tileSelected ? 0.0 : 1.0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                }
            }

            Text {
                anchors.bottom: heroLogo.bottom
                text: "Library"
                color: Theme.text
                font.family: Theme.sans
                font.weight: Font.Bold
                font.pixelSize: Theme.dp(58)
                opacity: page.tileSelected ? 1.0 : 0.0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                }
            }

            GameMetaLine {
                id: heroMeta
                anchors.top: heroLogo.bottom
                anchors.topMargin: Theme.dp(28)
                game: page.currentGame
                showYear: false
                opacity: page.tileSelected ? 0.0 : 1.0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                }
            }

            Text {
                anchors.verticalCenter: heroMeta.verticalCenter
                text: page.libraryCount + (page.libraryCount === 1 ? " game · " : " games · ")
                      + Format.totalPlayTime(page.librarySeconds) + " played"
                color: Theme.textSecondary
                font.family: Theme.sans
                font.pixelSize: Theme.dp(24)
                opacity: page.tileSelected ? 1.0 : 0.0

                Behavior on opacity {
                    NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                }
            }

            FocusScope {
                id: heroActions

                anchors.top: heroMeta.bottom
                anchors.topMargin: Theme.dp(34)
                width: buttons.width
                height: buttons.height

                property int index: 0
                readonly property int last: page.tileSelected ? 0 : 1

                function step(d) {
                    var next = Math.max(0, Math.min(last, index + d));
                    if (next === index) {
                        Sound.edge();
                        return;
                    }
                    index = next;
                    Sound.tick();
                }

                Row {
                    id: buttons
                    // Clears the focused pill's ring, which reaches 20 past its edge.
                    spacing: Theme.dp(36)
                    opacity: page.tileSelected ? 0.0 : 1.0
                    visible: opacity > 0.01

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                    }

                    PillButton {
                        label: page.playLabel
                        focused: heroActions.activeFocus && heroActions.index === 0
                        dimmed: heroActions.activeFocus && heroActions.index !== 0
                        onClicked: page.launchRequested(page.currentGame)
                    }

                    PillButton {
                        ghost: true
                        icon: "info"
                        label: "Details"
                        focused: heroActions.activeFocus && heroActions.index === 1
                        dimmed: heroActions.activeFocus && heroActions.index !== 1
                        onClicked: page.detailRequested(page.currentGame)
                    }
                }

                PillButton {
                    icon: "library"
                    label: "Open library"
                    focused: heroActions.activeFocus && page.tileSelected
                    opacity: page.tileSelected ? 1.0 : 0.0
                    visible: opacity > 0.01
                    onClicked: page.tabRequested(1)

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutCubic }
                    }
                }

                Keys.onLeftPressed: heroActions.step(-1)
                Keys.onRightPressed: heroActions.step(1)
                Keys.onUpPressed: page.chromeRequested()
                Keys.onDownPressed: {
                    Sound.panel();
                    rail.forceActiveFocus();
                }

                Keys.onPressed: {
                    if (api.keys.isAccept(event)) {
                        if (page.tileSelected) {
                            event.accepted = true;
                            if (!event.isAutoRepeat)
                                page.tabRequested(1);
                            return;
                        }
                        if (heroActions.index === 1) {
                            event.accepted = true;
                            page.detailRequested(page.currentGame);
                            return;
                        }
                        // Play falls through to the shell, which launches on release.
                    }
                    if (api.keys.isDetails(event) && page.tileSelected) {
                        event.accepted = true;
                        Sound.edge();
                        return;
                    }
                    if (api.keys.isCancel(event)) {
                        event.accepted = true;
                        Sound.cancel();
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

        CapsLabel {
            id: standInNote

            anchors.top: parent.top
            anchors.left: parent.left
            anchors.leftMargin: Theme.dp(90)
            size: Theme.dp(15)
            visible: page.standingIn
            text: "FROM YOUR LIBRARY · " + page.orderNames[page.railOrder].toUpperCase() + " GOES HERE"
        }

        ListView {
            id: rail

            anchors.top: parent.top
            anchors.topMargin: page.railGapTop + (page.standingIn ? standInNote.height + Theme.dp(14) : 0)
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
            model: page.railGames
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

            // The Library tile lives in the footer: it extends contentWidth without
            // disturbing originX, and it is not a game the model has to carry.
            footer: Item {
                width: page.railGap + page.slotSize + page.spread * 2
                height: page.cellSize

                LibraryTile {
                    width: page.cellSize
                    height: page.cellSize
                    anchors.bottom: parent.bottom
                    x: page.railGap + (page.slotSize - width) / 2 + (page.tileSelected ? 0 : page.spread)
                    selected: page.tileSelected
                    idleScale: page.idleScale
                    count: page.libraryCount
                    ringOpacity: rail.activeFocus || page.menuOpen ? 1.0 : Theme.ringIdle

                    Behavior on x {
                        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutQuint }
                    }

                    ClickArea {
                        // The card as drawn: idle, it is scaled down about its bottom edge.
                        readonly property real drawn: page.tileSelected ? 1.0 : page.idleScale
                        x: parent.width * (1 - drawn) / 2
                        y: parent.height * (1 - drawn)
                        width: parent.width * drawn
                        height: parent.height * drawn
                        acceptedButtons: Qt.LeftButton
                        onLeftClicked: {
                            if (!page.pickTile())
                                page.tabRequested(1);
                        }
                    }
                }
            }

            function slideToCurrent() {
                if (width <= 0)
                    return;
                // page.focusIndex still holds the old index inside onCurrentIndexChanged.
                var index = page.tileSelected ? count : currentIndex;
                var target = index * pitch - page.spread - width * 0.25;
                var maxX = Math.max(0, contentWidth - width);
                // Rows the model moves to the front are laid out left of the old
                // first card, so the content starts at originX, not at 0.
                contentX = originX + Math.max(0, Math.min(target, maxX));
            }

            onCurrentIndexChanged: slideToCurrent()
            onWidthChanged: slideToCurrent()
            onOriginXChanged: slideToCurrent()
            onCountChanged: {
                // The games can arrive after the view: start on the first, not on nothing.
                if (count > 0 && currentIndex < 0)
                    currentIndex = 0;
                slideToCurrent();
            }

            Keys.onLeftPressed: page.stepRail(-1)
            Keys.onRightPressed: page.stepRail(1)
            Keys.onUpPressed: {
                Sound.panel();
                heroActions.forceActiveFocus();
            }
            Keys.onDownPressed: Sound.edge()

            // On the tile, A opens the library and X has nothing to show; neither
            // may reach the shell, which would act on the last game.
            Keys.onPressed: {
                if (!page.tileSelected)
                    return;
                if (api.keys.isAccept(event)) {
                    event.accepted = true;
                    if (!event.isAutoRepeat)
                        page.tabRequested(1);
                    return;
                }
                if (api.keys.isDetails(event)) {
                    event.accepted = true;
                    Sound.edge();
                    return;
                }
            }

            Behavior on contentX {
                NumberAnimation { duration: Theme.durNudge; easing.type: Easing.OutQuint }
            }

            delegate: Item {
                id: tile

                readonly property bool selected: ListView.isCurrentItem && !page.tileSelected
                readonly property int delta: index - page.focusIndex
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

                    game: modelData
                    artSource: String(modelData.assets.tile) !== "" ? modelData.assets.tile : modelData.assets.boxFront
                    selected: tile.selected
                    selectedScale: 1.0
                    idleScale: page.idleScale
                    focusOrigin: Item.Bottom
                    cornerRadius: Theme.dp(Theme.radiusTile)
                    ringOpacity: rail.activeFocus || page.menuOpen ? 1.0 : Theme.ringIdle

                    Behavior on x {
                        NumberAnimation { duration: Theme.durBase; easing.type: Easing.OutQuint }
                    }
                }

                ClickArea {
                    // The card as drawn: idle, it is scaled down about its bottom centre.
                    readonly property real drawn: tile.selected ? 1.0 : page.idleScale
                    x: tileArt.x + tileArt.width * (1 - drawn) / 2
                    y: tileArt.y + tileArt.height * (1 - drawn)
                    width: tileArt.width * drawn
                    height: tileArt.height * drawn
                    onLeftClicked: {
                        if (!page.pickCard(index))
                            page.launchRequested(page.currentGame);
                    }
                    onRightClicked: page.menuRequested(page.pickCard(index))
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
