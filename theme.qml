import QtQuick 2.15
import "core"
import "ui"

FocusScope {
    id: root

    focus: true

    readonly property var tabNames: ["Home", "Library", "Collections", "Favourites", "Search"]
    property int tabIndex: 0
    property bool detailOpen: false
    property var detailGame: null

    // Repeater.itemAt() is not a binding source; the active loader publishes itself.
    property var activePage: null
    readonly property var focusedGame: detailOpen ? detailGame
                                                  : (activePage ? activePage.currentGame : null)

    Binding {
        target: Theme
        property: "vscale"
        value: root.height / 1080
    }

    function goToTab(index) {
        tabIndex = (index + tabNames.length) % tabNames.length;
    }

    function openDetail(game) {
        if (!game)
            return;
        detailGame = game;
        detailOpen = true;
    }

    function closeDetail() {
        detailOpen = false;
        // Qt clears the loader's focus from C++ without re-evaluating the binding.
        if (activePage)
            activePage.forceActiveFocus();
    }

    function launchGame(game, artItem) {
        if (!game || launchOverlay.running)
            return;
        launching = true;
        launchOverlay.begin(game, artItem);
    }

    property bool launching: false
    readonly property bool pageOwnsBackdrop: activePage ? activePage.ownsBackdrop : false

    property real scrimTop: activePage ? activePage.scrimTop : 0
    property real scrimMid: activePage ? activePage.scrimMid : 0
    property real scrimBottom: activePage ? activePage.scrimBottom : 0

    Behavior on scrimTop { NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic } }
    Behavior on scrimMid { NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic } }
    Behavior on scrimBottom { NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic } }

    Rectangle {
        anchors.fill: parent
        color: Theme.ground
    }

    BackgroundStage {
        anchors.fill: parent
        source: root.focusedGame ? root.focusedGame.assets.background : ""
        blurRadius: root.activePage ? root.activePage.backdropBlur : 18
        opacity: (root.launching || root.detailOpen || root.pageOwnsBackdrop) ? 0.0 : 1.0
        visible: opacity > 0.01

        Behavior on blurRadius {
            NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation {
                duration: root.launching ? Theme.durLaunch : Theme.durScene
                easing.type: root.launching ? Easing.InOutQuad : Easing.OutCubic
            }
        }
    }

    Item {
        anchors.fill: parent
        opacity: root.launching ? 0.0 : (root.detailOpen ? 0.0 : 1.0)
        scale: root.detailOpen ? 1.04 : 1.0
        visible: opacity > 0.01

        Behavior on opacity {
            NumberAnimation {
                duration: root.launching ? Theme.durLaunch : Theme.durScene
                easing.type: root.launching ? Easing.InOutQuad : Easing.OutCubic
            }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.00; color: Qt.rgba(0.055, 0.059, 0.075, root.scrimTop) }
                GradientStop { position: 0.42; color: Qt.rgba(0.055, 0.059, 0.075, root.scrimMid) }
                GradientStop { position: 1.00; color: Qt.rgba(0.055, 0.059, 0.075, root.scrimBottom) }
            }
        }

        Item {
            anchors.fill: parent
            opacity: root.activePage ? root.activePage.chromeScrim : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic }
            }

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: tabBar.height
                color: Theme.ground
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: hintBar.height
                color: Theme.ground
            }
        }

        TabBar {
            id: tabBar
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            tabs: root.tabNames
            currentIndex: root.tabIndex
        }

        Item {
            id: pageArea

            anchors.top: tabBar.bottom
            anchors.bottom: hintBar.top
            anchors.left: parent.left
            anchors.right: parent.right

            Repeater {
                model: [ "pages/HomePage.qml", "pages/LibraryPage.qml", "pages/CollectionsPage.qml",
                         "pages/FavouritesPage.qml", "pages/SearchPage.qml" ]

                Loader {
                    id: pageLoader

                    readonly property bool isActive: index === root.tabIndex
                    property bool activated: false

                    width: pageArea.width
                    height: pageArea.height
                    source: modelData
                    active: isActive || activated
                    focus: isActive
                    opacity: isActive ? 1.0 : 0.0
                    visible: opacity > 0.01
                    x: isActive ? 0 : (index > root.tabIndex ? 1 : -1) * Theme.dp(40)

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic }
                    }
                    Behavior on x {
                        NumberAnimation { duration: Theme.durView; easing.type: Easing.OutCubic }
                    }

                    function publish() {
                        if (isActive && item)
                            root.activePage = item;
                    }
                    onIsActiveChanged: publish()
                    onLoaded: {
                        activated = true;
                        publish();
                    }

                    Connections {
                        target: pageLoader.item
                        ignoreUnknownSignals: true
                        function onDetailRequested(game) { root.openDetail(game); }
                    }
                }
            }
        }

        HintBar {
            id: hintBar
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            hints: root.activePage ? root.activePage.hints : []
        }
    }

    Loader {
        id: detailLoader

        anchors.fill: parent
        active: root.detailOpen || detailLoader.opacity > 0.01
        source: "pages/DetailPage.qml"
        focus: root.detailOpen
        opacity: root.detailOpen ? 1.0 : 0.0
        scale: root.detailOpen ? 1.0 : 0.94

        onLoaded: {
            item.game = Qt.binding(function() { return root.detailGame; });
            item.forceActiveFocus();
        }

        Connections {
            target: detailLoader.item
            ignoreUnknownSignals: true
            function onLaunchRequested(game, artItem) { root.launchGame(game, artItem); }
            function onCloseRequested() { root.closeDetail(); }
        }

        Behavior on opacity {
            NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.durScene; easing.type: Easing.OutCubic }
        }
    }

    LaunchOverlay {
        id: launchOverlay
        anchors.fill: parent
        onFinished: root.launching = false
    }

    Keys.onPressed: {
        if (root.launching) {
            event.accepted = true;
            return;
        }
        if (event.isAutoRepeat)
            return;

        if (api.keys.isPrevPage(event)) {
            event.accepted = true;
            goToTab(root.tabIndex - 1);
            return;
        }
        if (api.keys.isNextPage(event)) {
            event.accepted = true;
            goToTab(root.tabIndex + 1);
            return;
        }
        if (api.keys.isAccept(event)) {
            event.accepted = true;
            if (root.activePage)
                launchGame(root.activePage.currentGame, root.activePage.focusedArtItem);
            return;
        }
        if (api.keys.isDetails(event)) {
            event.accepted = true;
            if (root.activePage)
                openDetail(root.activePage.currentGame);
            return;
        }
        if (api.keys.isCancel(event) && root.tabIndex !== 0) {
            event.accepted = true;
            goToTab(0);
            return;
        }
    }
}
