pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    enum Section { Light, Glass, Interference }

    required property Ui.Theme theme
    required property Item scenery
    required property int section
    readonly property Ui.EffectSettings settings: theme.effects

    spacing: theme.spacing

    component PreferenceToggle: Ui.UiSwitch {
        required property string key
        theme: samples.theme
        checked: samples.settings[key]
        onToggled: samples.settings[key] = checked
    }

    component Parameter: RowLayout {
        id: row

        required property string label
        required property string key
        required property real maximum
        property real minimum: 0
        property real step: 0
        property string unit: ""
        property int decimals: 2
        property bool live: true

        Layout.fillWidth: true
        spacing: 2 * samples.theme.spacing

        Ui.UiKeyValue {
            Layout.preferredWidth: 150
            theme: samples.theme
            label: row.label
            value: Number(slider.pressed && !slider.live ? slider.valueAt(slider.position) : slider.value)
                   .toLocaleString(Qt.locale(), 'f', row.decimals) + row.unit
            Accessible.ignored: true
        }

        Ui.UiSlider {
            id: slider

            property bool ready: false
            Layout.fillWidth: true
            theme: samples.theme
            Accessible.name: row.label
            from: row.minimum
            to: row.maximum
            stepSize: row.step
            live: row.live
            value: samples.settings[row.key]
            Component.onCompleted: ready = true
            onValueChanged: {
                if (ready && !live)
                    samples.settings[row.key] = value
            }
            onMoved: {
                if (live)
                    samples.settings[row.key] = value
            }
        }
    }

    component InterferenceGroup: ColumnLayout {
        id: group

        required property string label
        required property bool continuous
        Layout.fillWidth: true
        spacing: 6

        PreferenceToggle {
            text: group.label
            key: group.continuous ? "continuousEffectsEnabled" : "eventEffectsEnabled"
        }

        Repeater {
            model: [
                { label: qsTr("Interference"), amountLabel: qsTr("Interference strength"),
                  toggle: group.continuous ? "continuousInterferenceEnabled" : "interferenceEnabled",
                  amount: group.continuous ? "continuousInterferenceAmount" : "interferenceAmount",
                  maximum: 1, step: 0.01, decimals: 2 },
                { label: qsTr("Noise"), amountLabel: qsTr("Noise strength"),
                  toggle: group.continuous ? "continuousNoiseEnabled" : "noiseEnabled",
                  amount: group.continuous ? "continuousNoiseAmount" : "noiseAmount",
                  maximum: 0.2, step: 0.005, decimals: 3 },
                { label: qsTr("Scan sweep"), amountLabel: qsTr("Sweep intensity"),
                  toggle: group.continuous ? "continuousScanSweepEnabled" : "scanSweepEnabled",
                  amount: group.continuous ? "continuousScanSweepIntensity" : "scanSweepIntensity",
                  maximum: 1, step: 0.05, decimals: 2 }
            ]

            delegate: RowLayout {
                id: effect

                required property var modelData
                Layout.fillWidth: true
                spacing: 6

                PreferenceToggle {
                    Layout.preferredWidth: 118
                    text: effect.modelData.label
                    Accessible.name: qsTr("%1 %2").arg(group.label).arg(text)
                    key: effect.modelData.toggle
                }

                Ui.UiSlider {
                    id: slider

                    Layout.fillWidth: true
                    Layout.minimumWidth: 54
                    theme: samples.theme
                    Accessible.name: qsTr("%1 %2").arg(group.label).arg(effect.modelData.amountLabel)
                    to: effect.modelData.maximum
                    stepSize: effect.modelData.step
                    value: samples.settings[effect.modelData.amount]
                    onMoved: samples.settings[effect.modelData.amount] = value
                }

                Text {
                    Layout.preferredWidth: 40
                    horizontalAlignment: Text.AlignRight
                    text: slider.value.toLocaleString(Qt.locale(), 'f', effect.modelData.decimals)
                    color: samples.theme.text
                    font.family: samples.theme.monoFontFamily
                    font.pixelSize: samples.theme.fontSize
                    Accessible.ignored: true
                }
            }
        }
    }

    Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        backdropSource: samples.scenery
        title: {
            switch (samples.section) {
            case LightingSamples.Light: return qsTr("Scene lighting")
            case LightingSamples.Glass: return qsTr("Glass material")
            case LightingSamples.Interference: return qsTr("Signal interference")
            default: return ""
            }
        }

        StackLayout {
            width: parent.width
            currentIndex: samples.section

            ColumnLayout {
                spacing: samples.theme.spacing

                RowLayout {
                    spacing: 2 * samples.theme.spacing
                    PreferenceToggle { text: qsTr("Ambient light"); key: "ambientEnabled" }
                    PreferenceToggle { text: qsTr("Dynamic light"); key: "ambientDynamic" }
                    PreferenceToggle { text: qsTr("Bloom"); key: "bloomEnabled" }
                    PreferenceToggle { text: qsTr("Streak"); key: "bloomStreakEnabled" }
                }
                Parameter { label: qsTr("Ambient strength"); key: "ambientIntensity"; maximum: 0.6 }
                Parameter { label: qsTr("Bloom intensity"); key: "bloomIntensity"; maximum: 1.5 }
                Parameter {
                    label: qsTr("Bloom radius"); key: "bloomRadius"
                    minimum: 2; maximum: 24; unit: qsTr(" px"); decimals: 1
                }
                Parameter {
                    label: qsTr("Bloom resolution"); key: "bloomResolution"
                    minimum: 0.125; maximum: 1; step: 0.125; live: false; decimals: 3
                }
            }

            ColumnLayout {
                spacing: samples.theme.spacing

                RowLayout {
                    spacing: 2 * samples.theme.spacing
                    PreferenceToggle { text: qsTr("Transparency"); key: "transparencyEnabled" }
                    PreferenceToggle { text: qsTr("Dispersion"); key: "dispersionEnabled" }
                    PreferenceToggle { text: qsTr("Parallax"); key: "parallaxEnabled" }
                }
                Parameter {
                    label: qsTr("Glass blur"); key: "glassBlur"
                    maximum: 12; unit: qsTr(" px"); decimals: 1
                }
                Parameter {
                    label: qsTr("Dispersion distance"); key: "dispersionAmount"
                    maximum: 3; unit: qsTr(" px"); decimals: 1
                }
                Parameter {
                    label: qsTr("Parallax distance"); key: "parallaxStrength"
                    maximum: 12; unit: qsTr(" px"); decimals: 1
                }
            }

            GridLayout {
                columns: width >= 480 ? 2 : 1
                columnSpacing: 20
                uniformCellWidths: true

                InterferenceGroup { label: qsTr("Event"); continuous: false }
                InterferenceGroup { label: qsTr("Continuous"); continuous: true }
            }
        }
    }

    Ui.UiPanel {
        id: preview
        property int frequencyHundredths: 14180

        Layout.fillWidth: true
        Layout.preferredHeight: samples.section === LightingSamples.Light ? 125 : 82
        title: samples.section === LightingSamples.Light ? qsTr("Frequency") : qsTr("Material preview")
        theme: samples.theme
        backdropSource: samples.scenery
        Accessible.name: qsTr("Material preview")

        headerTools: Ui.UiButton {
            theme: samples.theme
            text: qsTr("Trigger signal")
            visible: samples.section === LightingSamples.Interference
            enabled: samples.settings.eventEffectsEnabled
            onClicked: preview.triggerSignalEffect()
        }

        RowLayout {
            visible: samples.section === LightingSamples.Light
            spacing: 2 * samples.theme.spacing

            Ui.UiTitle {
                text: Number(preview.frequencyHundredths / 100).toLocaleString(Qt.locale("C"), 'f', 2)
                variant: Ui.UiTitle.Readout
                theme: samples.theme
                Accessible.description: qsTr("Frequency")
            }

            ColumnLayout {
                spacing: 4

                Ui.UiButton {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 24
                    theme: samples.theme
                    text: "+"
                    Accessible.name: qsTr("Increase frequency")
                    enabled: preview.frequencyHundredths < 14800
                    onClicked: preview.frequencyHundredths += 5
                }

                Ui.UiButton {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: 24
                    theme: samples.theme
                    text: "−"
                    Accessible.name: qsTr("Decrease frequency")
                    enabled: preview.frequencyHundredths > 13600
                    onClicked: preview.frequencyHundredths -= 5
                }
            }
        }
    }
}
