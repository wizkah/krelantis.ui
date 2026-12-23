import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    required property Ui.Theme theme
    spacing: 8

    Ui.UiSwitch {
        theme: samples.theme
        text: qsTr("Notifications")
        checked: true
    }

    Ui.UiSwitch {
        theme: samples.theme
        text: qsTr("Sync in background")
    }

    Ui.UiSwitch {
        theme: samples.theme
        text: qsTr("Sync on metered networks")
        enabled: false
    }

    Ui.UiToggleButton {
        theme: samples.theme
        text: qsTr("Focus mode")
    }

    Ui.UiToggleButton {
        theme: samples.theme
        text: qsTr("Pinned")
        checked: true
    }
}
