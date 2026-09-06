import QtQuick 2.15
import SortFilterProxyModel 0.2
import "../core"
import "../core/Format.js" as Format
import "../ui"

FocusScope {
    id: page

    focus: true

    readonly property var currentGame: row.currentIndex >= 0 && favourites.count > 0
                                       ? favourites.get(row.currentIndex).modelData : null
    readonly property bool ownsBackdrop: false
    readonly property real backdropBlur: 30
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0.72
    readonly property real scrimMid: 0.82
    readonly property real scrimBottom: 0.96
    readonly property Item focusedArtItem: row.currentItem ? row.currentItem.artItem : null

    readonly property var hints: [
        { glyph: "A", label: "Launch" },
        { glyph: "X", label: "Details" },
        { glyph: "Y", label: "Remove from favourites" },
        { glyph: "LB RB", label: "Tabs" }
    ]

    readonly property real cellWidth: Theme.dp(336)
    readonly property real cellHeight: Theme.dp(504)
    readonly property real idleScale: 304 / 336

    property int totalSeconds: 0

    function refreshTotal() {
        var seconds = 0;
        for (var i = 0; i < favourites.count; i++)
            seconds += favourites.get(i).playTime;
        totalSeconds = seconds;
    }

    SortFilterProxyModel {
        id: favourites
        sourceModel: api.allGames
        filters: ValueFilter { roleName: "favorite"; value: true }
        sorters: RoleSorter { roleName: "playTime"; sortOrder: Qt.DescendingOrder }
        onCountChanged: page.refreshTotal()
    }

    Component.onCompleted: refreshTotal()

    Item {
        id: header

        anchors.top: parent.top
        anchors.topMargin: Theme.dp(44)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.dp(80)
        anchors.rightMargin: Theme.dp(80)
        height: headTitle.height

        Text {
            id: headTitle
            anchors.left: parent.left
            text: "Favourites"
            color: Theme.text
            font.family: Theme.sans
            font.weight: Font.Bold
            font.pixelSize: Theme.dp(46)
        }

        Text {
            anchors.left: headTitle.right
            anchors.leftMargin: Theme.dp(20)
            anchors.baseline: headTitle.baseline
            text: favourites.count + (favourites.count === 1 ? " game · " : " games · ")
                  + Format.totalPlayTime(page.totalSeconds)
            color: Theme.textMuted
            font.family: Theme.sans
            font.pixelSize: Theme.dp(24)
        }

        CapsLabel {
            anchors.right: parent.right
            anchors.baseline: headTitle.baseline
            text: "TOGGLED WITH Y HERE OR ON THE DETAIL PAGE"
        }
    }

    Text {
        anchors.centerIn: parent
        visible: favourites.count === 0
        text: "No favourites yet — press Y on a game to add one."
        color: Theme.textMuted
        font.family: Theme.sans
        font.pixelSize: Theme.dp(29)
    }

    ListView {
        id: row

        anchors.top: header.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right

        focus: true
        visible: favourites.count > 0
        orientation: ListView.Horizontal
        model: favourites
        spacing: Theme.dp(40)
        interactive: false
        // interactive:false would otherwise take arrow-key navigation with it.
        keyNavigationEnabled: true
        highlightFollowsCurrentItem: false
        cacheBuffer: page.cellWidth * 2

        leftMargin: Math.max(Theme.dp(80),
                             (width - (favourites.count * cellWidth + Math.max(0, favourites.count - 1) * spacing)) / 2)

        function slideToCurrent() {
            if (width <= 0 || contentWidth <= width)
                return;
            var step = page.cellWidth + spacing;
            var target = currentIndex * step - (width - page.cellWidth) / 2;
            var maxX = Math.max(0, contentWidth - width);
            contentX = Math.max(-leftMargin, Math.min(target, maxX));
        }

        onCurrentIndexChanged: slideToCurrent()

        Behavior on contentX {
            NumberAnimation { duration: Theme.durView; easing.type: Easing.OutQuint }
        }

        delegate: Item {
            id: card

            readonly property bool selected: ListView.isCurrentItem
            property alias artItem: art

            width: page.cellWidth
            height: row.height

            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.dp(18)

                CoverCard {
                    id: art
                    width: page.cellWidth
                    height: page.cellHeight
                    game: model
                    selected: card.selected
                    selectedScale: 1.0
                    idleScale: page.idleScale
                    cornerRadius: Theme.dp(14)
                    showHeart: false
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: page.cellWidth
                    horizontalAlignment: Text.AlignHCenter
                    text: model.title
                    color: card.selected ? Theme.text : Theme.textSecondary
                    font.family: Theme.sans
                    font.weight: card.selected ? Font.DemiBold : Font.Medium
                    font.pixelSize: Theme.dp(card.selected ? 27 : 24)
                    elide: Text.ElideRight
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Format.playTime(model.playTime)
                          + (card.selected && model.playCount > 0 ? " · " + Format.sessions(model.playCount) : "")
                    color: card.selected ? Theme.textSecondary : Theme.textMuted
                    font.family: Theme.sans
                    font.pixelSize: Theme.dp(21)
                }
            }
        }

        // Left unaccepted so the view's own navigation still moves the index.
        Keys.onLeftPressed: {
            event.accepted = false;
            row.currentIndex > 0 ? Sound.tick() : Sound.edge();
        }
        Keys.onRightPressed: {
            event.accepted = false;
            row.currentIndex < row.count - 1 ? Sound.tick() : Sound.edge();
        }
        Keys.onUpPressed: Sound.edge()
        Keys.onDownPressed: Sound.edge()

        Keys.onPressed: {
            if (api.keys.isFilters(event)) {
                event.accepted = true;
                if (page.currentGame) {
                    Sound.favourite(false);
                    page.currentGame.favorite = false;
                }
                return;
            }
        }
    }
}
