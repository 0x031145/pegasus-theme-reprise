import QtQuick 2.15
import SortFilterProxyModel 0.2
import "../core"
import "../ui"

FocusScope {
    id: page

    focus: true

    readonly property var currentGame: grid.currentIndex >= 0 && sorted.count > 0
                                       ? sorted.get(grid.currentIndex).modelData : null
    readonly property bool ownsBackdrop: false
    readonly property real backdropBlur: 18
    readonly property real chromeScrim: 0
    readonly property real scrimTop: 0.58
    readonly property real scrimMid: 0.74
    readonly property real scrimBottom: 0.95
    readonly property Item focusedArtItem: grid.focusedArtItem

    readonly property var hints: [
        { glyph: "A", label: "Launch" },
        { glyph: "X", label: "Details" },
        { glyph: "Y", label: "Sort" },
        { glyph: "LT RT", label: "Collection" },
        { glyph: "LB RB", label: "Tabs" }
    ]

    readonly property var sortNames: ["Last played", "Title", "Playtime", "Released"]
    property int sortMode: 0
    property int collectionIndex: 0

    readonly property var activeSource: collectionIndex === 0
                                        ? api.allGames
                                        : api.collections.get(collectionIndex - 1).games
    readonly property string collectionLabel: collectionIndex === 0
                                              ? "All collections"
                                              : api.collections.get(collectionIndex - 1).name

    readonly property int columns: 8
    readonly property real gap: Theme.dp(28)
    readonly property real sideMargin: Theme.dp(80)
    readonly property real gridMargin: sideMargin - gap / 2
    readonly property real cellWidth: (width - gridMargin * 2) / columns

    Component.onCompleted: {
        if (api.memory.has("librarySort"))
            sortMode = api.memory.get("librarySort");
        if (api.memory.has("libraryCollection"))
            collectionIndex = Math.min(api.memory.get("libraryCollection"), api.collections.count);
    }
    onSortModeChanged: api.memory.set("librarySort", sortMode)
    onCollectionIndexChanged: {
        api.memory.set("libraryCollection", collectionIndex);
        grid.currentIndex = 0;
        grid.contentY = 0;
    }

    SortFilterProxyModel {
        id: sorted
        sourceModel: page.activeSource
        sorters: [
            RoleSorter {
                roleName: "lastPlayed"
                sortOrder: Qt.DescendingOrder
                enabled: page.sortMode === 0
            },
            StringSorter {
                roleName: "title"
                enabled: page.sortMode === 1
            },
            RoleSorter {
                roleName: "playTime"
                sortOrder: Qt.DescendingOrder
                enabled: page.sortMode === 2
            },
            RoleSorter {
                roleName: "releaseYear"
                sortOrder: Qt.DescendingOrder
                enabled: page.sortMode === 3
            }
        ]
    }

    Item {
        id: header

        anchors.top: parent.top
        anchors.topMargin: Theme.dp(34)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: page.sideMargin
        anchors.rightMargin: page.sideMargin
        height: titleText.height + Theme.dp(14) + metaLine.height

        Text {
            id: titleText
            anchors.left: parent.left
            anchors.right: chips.left
            anchors.rightMargin: Theme.dp(40)
            text: page.currentGame ? page.currentGame.title : ""
            color: Theme.text
            font.family: Theme.sans
            font.weight: Font.Bold
            font.pixelSize: Theme.dp(58)
            elide: Text.ElideRight
        }

        GameMetaLine {
            id: metaLine
            anchors.top: titleText.bottom
            anchors.topMargin: Theme.dp(14)
            anchors.left: parent.left
            game: page.currentGame
        }

        Row {
            id: chips
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            spacing: Theme.dp(14)

            Chip {
                label: page.collectionLabel
                trailing: sorted.count.toString()
            }

            Chip {
                label: page.sortNames[page.sortMode]
                showSortIcon: true
            }
        }
    }

    CoverGrid {
        id: grid

        anchors.top: header.bottom
        anchors.topMargin: Theme.dp(34)
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: page.gridMargin
        anchors.rightMargin: page.gridMargin

        focus: true
        model: sorted
        columns: page.columns
        gap: page.gap
        cellWidth: page.cellWidth

        Keys.onPressed: {
            if (api.keys.isFilters(event)) {
                event.accepted = true;
                page.sortMode = (page.sortMode + 1) % page.sortNames.length;
                return;
            }
            if (api.keys.isPageUp(event)) {
                event.accepted = true;
                page.collectionIndex = (page.collectionIndex + api.collections.count) % (api.collections.count + 1);
                return;
            }
            if (api.keys.isPageDown(event)) {
                event.accepted = true;
                page.collectionIndex = (page.collectionIndex + 1) % (api.collections.count + 1);
                return;
            }
        }
    }
}
