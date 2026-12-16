pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Rendering metrics")
    subtitle: qsTr("Simulated telemetry")

    ColumnLayout {
        width: parent.width
        spacing: 2 * samples.theme.spacing

        Flow {
            id: metrics
            readonly property real metricWidth: 108

            Layout.preferredWidth: narrow.checked ? 240 : 3 * metricWidth + 2 * spacing
            Layout.maximumWidth: samples.availableWidth
            spacing: 2 * samples.theme.spacing

            Ui.UiKeyValue {
                width: Math.min(metrics.metricWidth, metrics.width)
                theme: samples.theme
                label: qsTr("FPS")
                value: load.checked ? "42" : "60"
            }

            Ui.UiKeyValue {
                width: Math.min(metrics.metricWidth, metrics.width)
                theme: samples.theme
                label: qsTr("Frame time")
                value: qsTr("%L1 ms").arg(load.checked ? 23.8 : 16.7)
            }

            Ui.UiKeyValue {
                width: Math.min(metrics.metricWidth, metrics.width)
                theme: samples.theme
                label: qsTr("Graphics API")
                value: "Direct3D 11"
            }
        }

        ColumnLayout {
            Layout.fillWidth: false
            Layout.preferredWidth: narrow.checked ? 205 : 3 * metrics.metricWidth + 2 * metrics.spacing
            Layout.maximumWidth: samples.availableWidth
            spacing: samples.theme.spacing / 2

            Repeater {
                model: [
                    { label: qsTr("Signal"), idle: qsTr("Stable"), loaded: qsTr("Weak") },
                    { label: qsTr("System load"), idle: "28%", loaded: "86%" },
                    { label: qsTr("Processor temperature"), idle: qsTr("46 °C"), loaded: qsTr("72 °C") },
                    { label: qsTr("Throughput"), idle: qsTr("1.2 GB/s"), loaded: qsTr("960 MB/s") }
                ]

                Ui.UiKeyValue {
                    required property var modelData
                    Layout.fillWidth: true
                    theme: samples.theme
                    arrangement: Ui.UiKeyValue.Inline
                    label: modelData.label
                    value: load.checked ? modelData.loaded : modelData.idle
                }
            }
        }

        RowLayout {
            spacing: 2 * samples.theme.spacing

            Ui.UiSwitch {
                id: load
                theme: samples.theme
                text: qsTr("Simulate load")
            }

            Ui.UiSwitch {
                id: narrow
                theme: samples.theme
                text: qsTr("Narrow layout")
            }
        }
    }
}
