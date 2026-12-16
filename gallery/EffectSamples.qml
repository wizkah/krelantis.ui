pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples
    required property Item dialogBackdrop
    title: qsTr("Signal surface")

    ColumnLayout {
        width: parent.width
        spacing: 0.75 * samples.theme.spacing

        Flow {
            Layout.fillWidth: true
            spacing: 2 * samples.theme.spacing

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Scanlines")
                checked: samples.theme.effects.scanlinesEnabled
                onToggled: samples.theme.effects.scanlinesEnabled = checked
            }

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Rolling band")
                checked: samples.theme.effects.rollingBandEnabled
                onToggled: samples.theme.effects.rollingBandEnabled = checked
            }

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Glow")
                checked: samples.theme.effects.glowEnabled
                onToggled: samples.theme.effects.glowEnabled = checked
            }

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Refraction")
                checked: samples.theme.effects.refractionEnabled
                onToggled: samples.theme.effects.refractionEnabled = checked
            }
        }

        Repeater {
            model: [
                { label: qsTr("Scanline strength"), key: "scanlineStrength", from: 0, to: 1, step: 0, unit: "" },
                { label: qsTr("Scanline spacing"), key: "scanlineSpacing", from: 3, to: 12, step: 0, unit: qsTr(" px") },
                { label: qsTr("Band speed"), key: "bandSpeed", from: 0, to: 2, step: 0, unit: qsTr(" cycles/s") },
                { label: qsTr("Glow intensity"), key: "glowIntensity", from: 0, to: 1, step: 0, unit: "" },
                { label: qsTr("Glow resolution"), key: "glowResolution", from: 64, to: 512, step: 32, unit: qsTr(" px") },
                { label: qsTr("Refraction strength"), key: "refractionStrength", from: 0, to: 1, step: 0, unit: "" }
            ]

            delegate: RowLayout {
                id: row
                required property var modelData
                Layout.fillWidth: true
                spacing: 2 * samples.theme.spacing

                Ui.UiKeyValue {
                    Layout.preferredWidth: 150
                    theme: samples.theme
                    label: row.modelData.label
                    value: Number(slider.pressed && !slider.live ? slider.valueAt(slider.position) : slider.value)
                           .toLocaleString(Qt.locale(), 'f', slider.live ? 2 : 0) + row.modelData.unit
                    Accessible.ignored: true
                }

                Ui.UiSlider {
                    id: slider
                    property bool ready: false
                    Layout.fillWidth: true
                    theme: samples.theme
                    Accessible.name: row.modelData.label
                    from: row.modelData.from
                    to: row.modelData.to
                    stepSize: row.modelData.step
                    live: row.modelData.key !== "glowResolution"
                    value: samples.theme.effects[row.modelData.key]
                    Component.onCompleted: ready = true
                    onValueChanged: {
                        if (ready)
                            samples.theme.effects[row.modelData.key] = value
                    }
                }
            }
        }

        Ui.UiButton {
            id: opener
            theme: samples.theme
            text: qsTr("Preview dialog material")
            onClicked: preview.open()
        }
    }

    Ui.UiDialog {
        id: preview
        theme: samples.theme
        backdropSource: samples.dialogBackdrop
        implicitWidth: 420
        title: qsTr("Material preview")
        subtitle: qsTr("Refraction requires Cinematic.")
        onOpened: closeButton.forceActiveFocus(Qt.TabFocusReason)
        onClosed: opener.forceActiveFocus(Qt.PopupFocusReason)

        RowLayout {
            width: parent.width

            Ui.UiButton {
                id: closeButton
                theme: samples.theme
                text: qsTr("Close")
                onClicked: preview.reject()
            }
        }
    }
}
