pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    required property Ui.Theme theme
    required property Item scenery
    readonly property Ui.EffectSettings settings: theme.effects
    property int errorCount: 0
    spacing: theme.spacing

    Ui.UiPanel {
        id: preview
        Layout.fillWidth: true
        Layout.preferredHeight: 112
        theme: samples.theme
        backdropSource: samples.scenery
        title: qsTr("Character preview")

        headerTools: Item {
            implicitWidth: action.visible ? action.implicitWidth : 0
            implicitHeight: action.implicitHeight

            Ui.UiButton {
                id: action
                anchors.fill: parent
                theme: samples.theme
                visible: text.length > 0
                Accessible.name: text
                text: {
                    switch (samples.theme.family) {
                    case "green": return qsTr("Acquire signal")
                    case "amber": return qsTr("Start measurement")
                    case "red": return qsTr("Raise error")
                    default: return ""
                    }
                }
                onClicked: {
                    if (samples.theme.family === "red") {
                        ++samples.errorCount
                        signalSurface.triggerAlert()
                    }
                    preview.triggerSignalEffect()
                }
            }
        }

        Ui.UiSignalSurface {
            id: signalSurface
            width: parent.width
            theme: samples.theme
            crtSignalEnabled: false

            RowLayout {
                width: parent.width
                spacing: 2 * samples.theme.spacing

                Ui.UiTitle {
                    text: "141.80"
                    variant: Ui.UiTitle.Readout
                    theme: samples.theme
                    Accessible.description: qsTr("Frequency")
                }

                Ui.UiStatusIndicator {
                    visible: samples.theme.family === "red"
                    theme: samples.theme
                    status: samples.errorCount > 0 ? Ui.UiStatusIndicator.Error : Ui.UiStatusIndicator.Info
                    text: samples.errorCount > 0 ? qsTr("Signal errors: %1").arg(samples.errorCount)
                                                  : qsTr("Monitoring")
                }

                Item { Layout.fillWidth: true }
            }
        }
    }

    Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        title: qsTr("Colour character")

        ColumnLayout {
            width: parent.width
            spacing: samples.theme.spacing

            RowLayout {
                Layout.fillWidth: true
                spacing: 2 * samples.theme.spacing

                Ui.UiKeyValue {
                    theme: samples.theme
                    Layout.preferredWidth: 150
                    label: qsTr("Character strength")
                    value: qsTr("%1%").arg(Math.round(strength.value * 100))
                    Accessible.ignored: true
                }

                Ui.UiSlider {
                    id: strength
                    Layout.fillWidth: true
                    theme: samples.theme
                    Accessible.name: qsTr("Character strength")
                    from: 0
                    to: 1.5
                    stepSize: 0.05
                    value: samples.settings.characterStrength
                    onMoved: samples.settings.characterStrength = value
                }
            }

            Flow {
                Layout.fillWidth: true
                spacing: 2 * samples.theme.spacing

                Repeater {
                    model: [
                        { label: qsTr("Streak"), key: "streak" },
                        { label: qsTr("Edge refraction"), key: "edgeRefraction" },
                        { label: qsTr("Pulse"), key: "pulse" },
                        { label: qsTr("Lock effect"), key: "lock" },
                        { label: qsTr("Grain"), key: "grain" },
                        { label: qsTr("Measuring line"), key: "measure" },
                        { label: qsTr("Focus sweep"), key: "focusSweep" },
                        { label: qsTr("Contrast pulse"), key: "contrastPulse" },
                        { label: qsTr("Flicker"), key: "flicker" },
                        { label: qsTr("Idle interference"), key: "idleInterference" },
                        { label: qsTr("Error interference"), key: "alertInterference" },
                        { label: qsTr("Depth"), key: "depth" },
                        { label: qsTr("Material"), key: "material" }
                    ].filter(effect => samples.settings.supportsCharacterEffect(samples.theme.family, effect.key))

                    delegate: Ui.UiSwitch {
                        required property var modelData
                        theme: samples.theme
                        text: modelData.label
                        checked: samples.settings.characterEffectEnabled(samples.theme.family, modelData.key)
                        onToggled: samples.settings.setCharacterEffectEnabled(samples.theme.family, modelData.key, checked)
                    }
                }

                Text {
                    visible: samples.theme.family === "neutral"
                    text: qsTr("Neutral has no colour effects.")
                    color: samples.theme.textSecondary
                    font.family: samples.theme.fontFamily
                    font.pixelSize: samples.theme.fontSize
                }

                RowLayout {
                    visible: samples.theme.family === "violet"
                    spacing: 4

                    Text {
                        text: qsTr("Parallax strength")
                        color: samples.theme.text
                        font.family: samples.theme.fontFamily
                        font.pixelSize: samples.theme.fontSize
                        Accessible.ignored: true
                    }

                    Ui.UiSlider {
                        id: parallax

                        Layout.preferredWidth: 100
                        theme: samples.theme
                        Accessible.name: qsTr("Parallax strength")
                        from: 0
                        to: 12
                        stepSize: 0.5
                        value: samples.settings.violetParallaxStrength
                        onMoved: samples.settings.violetParallaxStrength = value
                    }

                    Text {
                        Layout.preferredWidth: 42
                        text: qsTr("%1 px").arg(Number(parallax.value).toLocaleString(Qt.locale(), 'f', 1))
                        color: samples.theme.text
                        font.family: samples.theme.fontFamily
                        font.pixelSize: samples.theme.fontSize
                        Accessible.ignored: true
                    }
                }
            }

            GridLayout {
                Layout.fillWidth: true
                columns: width >= 480 ? 2 : 1
                uniformCellWidths: true
                columnSpacing: 2 * samples.theme.spacing
                rowSpacing: samples.theme.spacing / 2
                visible: parameters.count > 0

                Repeater {
                    id: parameters
                    model: [
                        { label: qsTr("Streak strength"), key: "streak", decimals: 2 },
                        { label: qsTr("Streak length"), key: "streakLength", decimals: 0, unit: qsTr(" px") },
                        { label: qsTr("Streak softness"), key: "streakSoftness", decimals: 1, unit: qsTr(" px") },
                        { label: qsTr("Edge shift"), key: "edgeRefraction", decimals: 1, unit: qsTr(" px") },
                        { label: qsTr("Pulse strength"), key: "pulse", decimals: 2 },
                        { label: qsTr("Pulse rate"), key: "pulseRate", decimals: 2, unit: qsTr(" Hz") },
                        { label: qsTr("Lock strength"), key: "lock", decimals: 2 },
                        { label: qsTr("Lock duration"), key: "lockDuration", decimals: 0, unit: qsTr(" ms") },
                        { label: qsTr("Grain strength"), key: "grain", decimals: 2 },
                        { label: qsTr("Grain size"), key: "grainSize", decimals: 1, unit: qsTr(" px") },
                        { label: qsTr("Measuring line strength"), key: "measure", decimals: 2 },
                        { label: qsTr("Measurement duration"), key: "measureDuration", decimals: 0, unit: qsTr(" ms") },
                        { label: qsTr("Focus sweep strength"), key: "focusSweep", decimals: 2 },
                        { label: qsTr("Contrast pulse strength"), key: "contrastPulse", decimals: 2 },
                        { label: qsTr("Contrast pulse duration"), key: "contrastDuration", decimals: 0, unit: qsTr(" ms") },
                        { label: qsTr("Flicker strength"), key: "flicker", decimals: 2 },
                        { label: qsTr("Idle shift"), key: "idleInterference", decimals: 1, unit: qsTr(" px") },
                        { label: qsTr("Error shift"), key: "alertInterference", decimals: 2, unit: qsTr(" px") },
                        { label: qsTr("Error duration"), key: "alertDuration", decimals: 0, unit: qsTr(" ms") },
                        { label: qsTr("Depth strength"), key: "depth", decimals: 2 },
                        { label: qsTr("Depth grid spacing"), key: "depthSpacing", decimals: 0, unit: qsTr(" px") },
                        { label: qsTr("Material strength"), key: "material", decimals: 2 }
                    ].filter(parameter => samples.settings.characterParameterRange(samples.theme.family, parameter.key))

                    delegate: RowLayout {
                        id: parameter
                        required property var modelData
                        readonly property var range: samples.settings.characterParameterRange(samples.theme.family, modelData.key)
                        Layout.fillWidth: true
                        spacing: samples.theme.spacing

                        Ui.UiKeyValue {
                            Layout.preferredWidth: 135
                            theme: samples.theme
                            label: parameter.modelData.label
                            value: Number(parameterSlider.value).toLocaleString(Qt.locale(), 'f', parameter.modelData.decimals)
                                   + (parameter.modelData.unit ?? "")
                            Accessible.ignored: true
                        }

                        Ui.UiSlider {
                            id: parameterSlider
                            Layout.fillWidth: true
                            theme: samples.theme
                            Accessible.name: parameter.modelData.label
                            from: parameter.range?.minimum ?? 0
                            to: parameter.range?.maximum ?? 1
                            stepSize: parameter.range?.step ?? 0
                            value: samples.settings.characterParameter(samples.theme.family, parameter.modelData.key)
                            onMoved: samples.settings.setCharacterParameter(samples.theme.family, parameter.modelData.key, value)
                        }
                    }
                }
            }
        }
    }
}
