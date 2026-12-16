pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: grid

    required property Theme theme
    property EffectSettings settings: theme.effects
    property color lineColor: theme.panelBorder
    property bool anchored: false

    GridLayer {
        anchors.fill: parent
        settings: grid.settings
        tint: grid.lineColor
        anchored: grid.anchored
    }
}
