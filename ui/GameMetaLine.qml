import QtQuick 2.15
import "../core"
import "../core/Format.js" as Format

Row {
    id: root

    property var game: null
    property bool showCollection: true
    property bool showYear: true

    spacing: Theme.dp(18)

    Component {
        id: dot
        Rectangle {
            width: Theme.dp(5)
            height: Theme.dp(5)
            radius: width / 2
            color: Theme.textFaint
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Text {
        id: collectionText
        visible: root.showCollection && text !== ""
        text: root.game && root.game.collections.count > 0 ? root.game.collections.get(0).name : ""
        color: Theme.textSecondary
        font.family: Theme.sans
        font.pixelSize: Theme.dp(24)
    }

    Loader { sourceComponent: collectionText.visible && (root.showYear ? yearText.visible : playText.visible) ? dot : null; anchors.verticalCenter: collectionText.verticalCenter }

    Text {
        id: yearText
        visible: root.showYear && text !== ""
        text: root.game && root.game.releaseYear > 0 ? root.game.releaseYear : ""
        color: Theme.textSecondary
        font.family: Theme.sans
        font.pixelSize: Theme.dp(24)
    }

    Loader { sourceComponent: yearText.visible && playText.visible ? dot : null; anchors.verticalCenter: collectionText.verticalCenter }

    Text {
        id: playText
        visible: text !== ""
        text: root.game ? Format.playTime(root.game.playTime) : ""
        color: Theme.text
        font.family: Theme.sans
        font.pixelSize: Theme.dp(24)
    }

    Loader { sourceComponent: playText.visible ? dot : null; anchors.verticalCenter: collectionText.verticalCenter }

    Text {
        visible: text !== ""
        text: root.game ? Format.lastPlayed(root.game.lastPlayed) : ""
        color: Theme.textSecondary
        font.family: Theme.sans
        font.pixelSize: Theme.dp(24)
    }
}
