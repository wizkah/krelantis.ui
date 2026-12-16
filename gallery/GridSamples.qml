pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    required property Ui.Theme theme
    required property Item scenery
    readonly property Ui.EffectSettings settings: theme.effects

    spacing: theme.spacing

    Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        backdropSource: samples.scenery
        title: qsTr("Grid settings")

        ColumnLayout {
            width: parent.width
            spacing: samples.theme.spacing

            RowLayout {
                Layout.fillWidth: true
                spacing: 2 * samples.theme.spacing

                Ui.UiTabBar {
                    theme: samples.theme
                    Accessible.name: qsTr("Grid mode")
                    model: [qsTr("Off"), qsTr("Static"), qsTr("GPU")]
                    currentIndex: samples.settings.gridMode
                    onCurrentIndexChanged: {
                        if (currentIndex >= 0)
                            samples.settings.gridMode = currentIndex
                    }
                }

                Ui.UiTabBar {
                    theme: samples.theme
                    Accessible.name: qsTr("Grid alignment")
                    model: [qsTr("Global"), qsTr("Local"), qsTr("Anchored")]
                    currentIndex: samples.settings.gridAlignment
                    onCurrentIndexChanged: {
                        if (currentIndex >= 0)
                            samples.settings.gridAlignment = currentIndex
                    }
                }
            }

            Repeater {
                model: [
                    { label: qsTr("Grid spacing"), key: "gridSpacing", from: 6, to: 48, step: 1, unit: qsTr(" px") },
                    { label: qsTr("Minor line opacity"), key: "gridMinorOpacity", from: 0, to: 0.5, step: 0, unit: "" },
                    { label: qsTr("Major line opacity"), key: "gridMajorOpacity", from: 0, to: 0.6, step: 0, unit: "" },
                    { label: qsTr("Major line interval"), key: "gridMajorEvery", from: 0, to: 8, step: 1, unit: "" }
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
                        value: Number(slider.value).toLocaleString(Qt.locale(), 'f', row.modelData.step ? 0 : 2)
                               + row.modelData.unit
                        Accessible.ignored: true
                    }

                    Ui.UiSlider {
                        id: slider
                        Layout.fillWidth: true
                        theme: samples.theme
                        Accessible.name: row.modelData.label
                        from: row.modelData.from
                        to: row.modelData.to
                        stepSize: row.modelData.step
                        value: samples.settings[row.modelData.key]
                        onMoved: samples.settings[row.modelData.key] = value
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 2 * samples.theme.spacing

                Ui.UiButton {
                    theme: samples.theme
                    text: qsTr("Reset grid")
                    onClicked: samples.settings.resetGrid()
                }

                Ui.UiSwitch {
                    id: offset
                    theme: samples.theme
                    text: qsTr("Offset preview")
                }
            }
        }
    }

    Ui.UiPanel {
        Layout.preferredWidth: Math.min(290, samples.width - 80)
        Layout.preferredHeight: 85
        Layout.leftMargin: offset.checked ? 53 : 26
        theme: samples.theme
        backdropSource: samples.scenery
        title: qsTr("Grid preview")
    }
}
