pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Hotkey field")

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing

        Ui.UiHotkeyField {
            id: field

            Layout.fillWidth: true
            theme: samples.theme
            sequence: "Ctrl+Alt+Space"
            Accessible.name: qsTr("Launcher hotkey")
            // The host decides whether a combination can be registered.
            onAccepted: sequence => errorText = sequence === "Ctrl+Alt+Delete" ? qsTr("This combination is reserved.") : ""
            onCleared: errorText = ""
        }

        Text {
            Layout.fillWidth: true
            text: field.errorText.length > 0 ? field.errorText : qsTr("Click the field, then press a combination.")
            color: field.errorText.length > 0 ? samples.theme.error : samples.theme.textSecondary
            font.family: samples.theme.fontFamily
            font.pixelSize: 12
            wrapMode: Text.Wrap
            Accessible.ignored: true
        }
    }
}
