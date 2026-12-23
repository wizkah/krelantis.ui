pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Measurement instruments")
    subtitle: qsTr("Simulated sensor data")

    property bool live: true
    property real time: 0
    property var signalHistory: []
    property var loadHistory: []

    readonly property real signalLevel: 0.62 + 0.24 * Math.sin(time * 0.9) + 0.12 * Math.sin(time * 3.7)
    readonly property real load: 0.38 + 0.18 * Math.sin(time * 0.37 + 2)

    function sample(): void {
        time += 0.1
        signalHistory = signalHistory.concat(100 * signalLevel).slice(-chart.capacity)
        loadHistory = loadHistory.concat(100 * load).slice(-chart.capacity)
    }

    Component.onCompleted: {
        for (let i = 0; i < 120; ++i)
            sample()
    }

    Timer {
        interval: 100
        repeat: true
        running: samples.live && samples.visible && samples.Window.window?.visible === true
        onTriggered: samples.sample()
    }

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing

        RowLayout {
            Layout.fillWidth: true
            spacing: samples.theme.spacing

            Ui.UiVuMeter {
                Layout.fillWidth: true
                Layout.preferredHeight: 170
                theme: samples.theme
                label: qsTr("Input level")
                level: samples.signalLevel
                valueText: qsTr("%1%").arg(Math.round(100 * level))
            }

            Ui.UiCompass {
                Layout.preferredWidth: 170
                Layout.preferredHeight: 170
                theme: samples.theme
                heading: 248 + 40 * Math.sin(samples.time * 0.25)
                bearing: 275
            }

            Ui.UiReadout {
                Layout.preferredWidth: 150
                Layout.alignment: Qt.AlignVCenter
                theme: samples.theme
                size: Ui.UiReadout.Large
                label: qsTr("Frequency")
                value: (141.8 + 0.05 * Math.sin(samples.time)).toFixed(2)
                unit: "MHz"
                detail: qsTr("CH 03 // CODEC")
            }
        }

        Ui.UiChart {
            id: chart
            Layout.fillWidth: true
            Layout.preferredHeight: 170
            theme: samples.theme
            title: qsTr("Telemetry history")
            sampleInterval: 0.1
            unit: "%"
            series: [
                { name: qsTr("Signal"), values: samples.signalHistory },
                { name: qsTr("Load"), values: samples.loadHistory }
            ]
        }

        Ui.UiWaveform {
            Layout.fillWidth: true
            Layout.preferredHeight: 120
            theme: samples.theme
            label: qsTr("Waveform")
            samples: samples.signalHistory.map((value, i) => (value / 100) * Math.sin(i * 0.9))
        }

        Ui.UiSpectrum {
            Layout.fillWidth: true
            Layout.preferredHeight: 100
            theme: samples.theme
            label: qsTr("Spectrum")
            values: samples.loadHistory.slice(-32).map(value => value / 100)
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 3 * samples.theme.spacing

            Ui.UiReadout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                theme: samples.theme
                label: qsTr("Signal quality")
                value: Math.round(100 * samples.signalLevel).toString()
                unit: "%"
                level: samples.signalLevel
                warnAt: 0.85
            }

            Ui.UiReadout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                theme: samples.theme
                label: qsTr("Temperature")
                value: (40 + 60 * samples.load).toFixed(1)
                unit: "°C"
                level: samples.load
                warnAt: 0.8
            }

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Live")
                checked: samples.live
                onToggled: samples.live = checked
            }
        }
    }
}
