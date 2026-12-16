pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Icons")

    RowLayout {
        width: parent.width
        spacing: samples.theme.spacing * 2

        Repeater {
            model: [
                { name: qsTr("Mail"), unavailable: false },
                { name: qsTr("Notes"), unavailable: false },
                { name: qsTr("Calendar"), unavailable: false },
                { name: qsTr("Photos"), unavailable: false },
                { name: qsTr("Sketchbook"), unavailable: true }
            ]

            Ui.UiIcon {
                required property var modelData

                theme: samples.theme
                name: modelData.name
                unavailable: modelData.unavailable
                implicitWidth: 40
                implicitHeight: 40
            }
        }
    }
}
