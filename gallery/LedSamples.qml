pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Presence markers")

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing

        Repeater {
            model: [
                { name: qsTr("Mail"), state: Ui.UiStatusLed.Active },
                { name: qsTr("Notes"), state: Ui.UiStatusLed.Standby },
                { name: qsTr("Calendar"), state: Ui.UiStatusLed.Inactive }
            ]

            RowLayout {
                id: row

                required property var modelData

                spacing: samples.theme.spacing

                Ui.UiStatusLed {
                    theme: samples.theme
                    state: row.modelData.state
                    text: row.modelData.name
                }

                Text {
                    text: row.modelData.name
                    color: samples.theme.text
                    font.family: samples.theme.fontFamily
                    font.pixelSize: samples.theme.fontSize
                    Accessible.ignored: true
                }
            }
        }
    }
}
