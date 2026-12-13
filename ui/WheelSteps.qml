import QtQuick 2.15

// Wheel and touchpad scrolling as whole steps: +1 is down or right, -1 up or left.
// Takes no buttons, so clicks reach whatever lies underneath.
MouseArea {
    id: area

    signal stepped(int step)

    // One notch of a mouse wheel; a touchpad sends many small deltas instead.
    readonly property real notch: 120
    property real pending: 0

    acceptedButtons: Qt.NoButton

    onWheel: function(wheel) {
        var delta = -(wheel.angleDelta.y !== 0 ? wheel.angleDelta.y : wheel.angleDelta.x);
        if (delta === 0)
            return;
        if ((delta > 0) !== (area.pending > 0))
            area.pending = 0;
        area.pending += delta;
        while (Math.abs(area.pending) >= area.notch) {
            var step = area.pending > 0 ? 1 : -1;
            area.pending -= step * area.notch;
            area.stepped(step);
        }
    }
}
