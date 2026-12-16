pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

GridLayout {
    id: samples

    required property Ui.Theme theme
    columns: 2
    columnSpacing: 20
    rowSpacing: 16

    component Example: ColumnLayout {
        id: example

        required property string label
        property alias field: editor

        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        Layout.preferredWidth: 200
        Layout.minimumWidth: 0
        spacing: 8

        Text {
            text: example.label
            color: samples.theme.text
            font.family: samples.theme.fontFamily
            font.pixelSize: 14
            Accessible.ignored: true
        }

        Ui.UiTextField {
            id: editor

            Layout.fillWidth: true
            theme: samples.theme
            Accessible.name: example.label
        }

        Text {
            Layout.fillWidth: true
            text: editor.errorText
            color: samples.theme.error
            font.family: samples.theme.fontFamily
            font.pixelSize: 12
            wrapMode: Text.Wrap
            visible: text.length > 0
            Accessible.ignored: true
        }
    }

    Example {
        label: qsTr("Display name")
        field.placeholderText: qsTr("Enter a name")
    }

    Example {
        label: qsTr("Search")
        field.placeholderText: qsTr("Enter a search term")
    }

    Example {
        label: qsTr("Alias")
        field.text: "AB"
        field.errorText: field.text.trim().length < 3 ? qsTr("Use at least three characters.") : ""
    }

    Example {
        label: qsTr("Account ID")
        field.text: qsTr("Assigned automatically")
        field.enabled: false
    }
}
