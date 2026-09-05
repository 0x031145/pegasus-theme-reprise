import QtQuick 2.15
import "../core"

GridView {
    id: grid

    property int columns: 8
    property real gap: Theme.dp(28)
    property bool selectionActive: true
    readonly property real coverWidth: cellWidth - gap
    readonly property Item focusedArtItem: currentItem ? currentItem.artItem : null

    cellHeight: coverWidth * 1.5 + gap
    interactive: false
    // interactive:false would otherwise take arrow-key navigation with it.
    keyNavigationEnabled: true
    highlightFollowsCurrentItem: false
    clip: true
    cacheBuffer: cellHeight * 2

    function scrollToCurrent() {
        if (height <= 0 || cellHeight <= 0 || contentHeight <= height)
            return;
        var rowTop = Math.floor(currentIndex / columns) * cellHeight;
        var target = contentY;
        if (rowTop < contentY)
            target = rowTop;
        else if (rowTop + cellHeight > contentY + height)
            target = rowTop + cellHeight - height;
        var maxY = Math.max(0, contentHeight - height);
        contentY = Math.max(0, Math.min(target, maxY));
    }

    onCurrentIndexChanged: scrollToCurrent()
    onHeightChanged: scrollToCurrent()

    Behavior on contentY {
        NumberAnimation { duration: Theme.durView; easing.type: Easing.OutQuint }
    }

    delegate: Item {
        id: cell

        readonly property bool selected: GridView.isCurrentItem
        property alias artItem: cover

        width: grid.cellWidth
        height: grid.cellHeight

        CoverCard {
            id: cover
            anchors.centerIn: parent
            width: grid.coverWidth
            height: grid.coverWidth * 1.5
            game: model
            selected: cell.selected && grid.selectionActive
        }
    }
}
