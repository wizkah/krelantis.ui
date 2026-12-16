pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Tooltips")

    RowLayout {
        width: parent.width
        spacing: samples.theme.spacing

        Repeater {
            model: [
                { label: qsTr("Mail"), hint: qsTr("Open Mail") },
                { label: qsTr("Notes"), hint: qsTr("Open Notes, or start a new instance with Shift") },
                { label: qsTr("Calendar"), hint: qsTr("Calendar is not reachable: the volume is missing") }
            ]

            Ui.UiButton {
                id: button

                required property var modelData

                theme: samples.theme
                text: modelData.label

                HoverHandler { id: hover }

                Ui.UiToolTip {
                    theme: samples.theme
                    text: button.modelData.hint
                    visible: hover.hovered
                }
            }
        }
    }
}
