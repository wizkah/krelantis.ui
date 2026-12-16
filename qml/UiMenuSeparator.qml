import QtQuick
import QtQuick.Templates as Controls

// A divider between groups of UiMenu entries.
Controls.MenuSeparator {
    id: separator

    required property Theme theme

    padding: theme.spacing / 2
    implicitHeight: topPadding + bottomPadding + 1

    contentItem: Rectangle {
        implicitWidth: 120
        implicitHeight: 1
        color: separator.theme.listDivider
    }
}
