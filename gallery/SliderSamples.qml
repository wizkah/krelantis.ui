pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Signal level")
    subtitle: qsTr("−60 to 0 dB")

    component GainSample: ColumnLayout {
        id: sample

        required property string label
        required property real stepSize

        spacing: samples.theme.spacing

        Ui.UiKeyValue {
            theme: samples.theme
            label: sample.label
            value: qsTr("%L1 dB").arg(Math.round(gain.value * 10) / 10)
        }

        Ui.UiSlider {
            id: gain
            Layout.preferredWidth: 320
            Layout.maximumWidth: samples.availableWidth
            theme: samples.theme
            from: -60
            to: 0
            value: -30
            stepSize: sample.stepSize
            Accessible.name: sample.label
            Accessible.description: qsTr("Decibels")
        }
    }

    ColumnLayout {
        width: parent.width
        spacing: 2 * samples.theme.spacing

        GainSample {
            label: qsTr("Stepped gain (5 dB)")
            stepSize: 5
        }

        GainSample {
            label: qsTr("Continuous gain")
            stepSize: 0
        }
    }
}
