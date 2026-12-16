pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Connection states")

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing

        Ui.UiStatusIndicator {
            theme: samples.theme
            text: qsTr("Connecting")
        }

        Ui.UiStatusIndicator {
            theme: samples.theme
            status: Ui.UiStatusIndicator.Success
            text: qsTr("Connected")
        }

        Ui.UiStatusIndicator {
            theme: samples.theme
            status: Ui.UiStatusIndicator.Warning
            text: qsTr("Weak signal")
        }

        Ui.UiStatusIndicator {
            theme: samples.theme
            status: Ui.UiStatusIndicator.Error
            text: qsTr("Connection lost")
        }
    }
}
