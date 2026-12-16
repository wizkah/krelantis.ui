pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    required property Ui.Theme theme
    required property Item scenery
    spacing: 16

    component Label: Text {
        color: samples.theme.text
        font.family: samples.theme.fontFamily
        font.pixelSize: 14
    }

    Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        backdropSource: samples.scenery
        title: qsTr("Session settings")
        subtitle: qsTr("Local workspace")
        glyph: "◉"
        headerTools: Ui.UiButton {
            text: qsTr("Reset")
            theme: samples.theme
            onClicked: notifications.checked = true
        }

        Ui.UiSwitch {
            id: notifications
            text: qsTr("Session notifications")
            theme: samples.theme
            checked: true
        }
    }

    Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        backdropSource: samples.scenery
        Accessible.name: qsTr("Notification summary")

        Label {
            text: notifications.checked
                  ? qsTr("Session notifications are on.")
                  : qsTr("Session notifications are off.")
        }
    }
}
