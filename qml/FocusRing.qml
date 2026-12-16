import QtQuick

Rectangle {
    id: ring

    required property Theme theme

    anchors.fill: parent
    anchors.margins: -3
    radius: theme.radius
    color: "transparent"
    border.width: 2
    border.color: theme.focus

    Rectangle {
        z: -1
        anchors.fill: parent
        anchors.margins: -1
        radius: ring.radius + 1
        color: "transparent"
        // Separate the focus stroke from selected fills and bright scene details.
        border.width: ring.border.width + 2
        border.color: ring.theme.background
    }
}
