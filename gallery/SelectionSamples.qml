pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

RowLayout {
    id: samples

    required property Ui.Theme theme
    spacing: 20

    component Label: Text {
        color: samples.theme.text
        font.family: samples.theme.fontFamily
        font.pixelSize: 14
        Accessible.ignored: true
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: 8

        Label {
            id: modeLabel
            text: qsTr("Sync mode")
        }

        Ui.UiSelect {
            Layout.fillWidth: true
            theme: samples.theme
            Accessible.name: modeLabel.text
            textRole: "label"
            valueRole: "value"
            model: [
                { label: qsTr("Automatic"), value: "automatic" },
                { label: qsTr("When idle"), value: "idle" },
                { label: qsTr("Manual"), value: "manual" }
            ]
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: 8

        Label {
            id: accountLabel
            text: qsTr("Account mode")
        }

        Ui.UiSelect {
            Layout.fillWidth: true
            theme: samples.theme
            Accessible.name: accountLabel.text
            model: [qsTr("Managed")]
            enabled: false
        }
    }
}
