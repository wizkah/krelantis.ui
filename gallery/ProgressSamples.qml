pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Background tasks")

    ColumnLayout {
        width: parent.width
        spacing: 2 * samples.theme.spacing

        ColumnLayout {
            spacing: samples.theme.spacing

            Ui.UiKeyValue {
                theme: samples.theme
                label: download.Accessible.name
                value: qsTr("%L1%").arg(download.value)
                Accessible.ignored: true
            }

            Ui.UiProgressBar {
                id: download
                Layout.preferredWidth: 320
                Layout.maximumWidth: samples.availableWidth
                theme: samples.theme
                to: 100
                value: 60
                Accessible.name: qsTr("Download")
            }
        }

        ColumnLayout {
            spacing: samples.theme.spacing

            Ui.UiStatusIndicator {
                theme: samples.theme
                text: discovery.Accessible.name
                Accessible.ignored: true
            }

            Ui.UiProgressBar {
                id: discovery
                Layout.preferredWidth: 320
                Layout.maximumWidth: samples.availableWidth
                theme: samples.theme
                indeterminate: true
                Accessible.name: qsTr("Searching for devices")
            }
        }

        Ui.UiSwitch {
            id: motion
            theme: samples.theme
            text: qsTr("Reduced motion")
            checked: samples.theme.effects.reducedMotion
            onToggled: samples.theme.effects.reducedMotion = checked
        }
    }
}
