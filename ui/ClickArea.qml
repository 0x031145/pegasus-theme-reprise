import QtQuick 2.15

// The mouse on something selectable: left click and right click.
// The second click of a double click counts as a click of its own. A view may
// slide between the two, so it can land on a different item, and treating it
// as a double click could start a game other than the one clicked first.
MouseArea {
    signal leftClicked()
    signal rightClicked()

    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor

    onClicked: function(mouse) {
        if (mouse.button === Qt.RightButton)
            rightClicked();
        else
            leftClicked();
    }
    onDoubleClicked: function(mouse) {
        if (mouse.button === Qt.LeftButton)
            leftClicked();
    }
}
