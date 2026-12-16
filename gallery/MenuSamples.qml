pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Context menu")

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing

        Ui.UiButton {
            id: opener

            theme: samples.theme
            text: qsTr("Open menu")
            onClicked: menu.popup(0, height)

            Ui.UiMenu {
                id: menu

                theme: samples.theme
                title: qsTr("Entry actions")

                Ui.UiMenuItem { theme: samples.theme; text: qsTr("Move up"); onTriggered: result.text = text }
                Ui.UiMenuItem { theme: samples.theme; text: qsTr("Move down"); onTriggered: result.text = text }
                Ui.UiMenuSeparator { theme: samples.theme }
                Ui.UiMenuItem {
                    theme: samples.theme
                    text: qsTr("Hidden")
                    checkable: true
                    onTriggered: result.text = text + (checked ? " on" : " off")
                }
                Ui.UiMenuItem { theme: samples.theme; text: qsTr("Remove"); enabled: false }
            }
        }

        Text {
            id: result

            text: qsTr("No action yet")
            color: samples.theme.textSecondary
            font.family: samples.theme.fontFamily
            font.pixelSize: samples.theme.fontSize
            Accessible.ignored: true
        }
    }
}
