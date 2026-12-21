pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as Controls
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: samples

    required property Ui.Theme theme
    readonly property Ui.EffectSettings settings: theme.effects
    property int frameIndex: 0

    spacing: 12

    Ui.EffectSettings {
        id: instrumentGrid

        profile: samples.settings.profile
        gridMode: Ui.EffectSettings.GridGpu
        gridSpacing: samples.settings.gridSpacing
        gridMinorOpacity: samples.settings.gridMinorOpacity
        gridMajorOpacity: samples.settings.gridMajorOpacity
        gridMajorEvery: samples.settings.gridMajorEvery
    }

    component CrtPanel: Ui.UiPanel {
        Layout.fillWidth: true
        theme: samples.theme
        padding: 12
        headerHeight: 44
    }

    CrtPanel {
        objectName: "crtPreview"
        title: qsTr("CRT preview")

        headerTools: [
            Ui.UiButton {
                theme: samples.theme
                text: qsTr("Step signal")
                onClicked: {
                    ++samples.frameIndex
                    waveform.triggerRasterBuild()
                }
            },
            Ui.UiButton {
                theme: samples.theme
                text: qsTr("Lose sync")
                enabled: waveform.hsync > 0
                onClicked: waveform.triggerSyncLoss()
            }
        ]

        Rectangle {
            width: parent.width
            implicitHeight: 90
            height: implicitHeight
            color: "transparent"
            border.color: samples.theme.signalBorder
            border.width: 1

            Ui.UiSignalSurface {
                id: waveform

                objectName: "crtWaveform"
                anchors.fill: parent
                anchors.margins: 1
                theme: samples.theme
                redCharacterEnabled: false
                backgroundColor: Qt.alpha(samples.theme.signalBackground, samples.settings.transparencyEnabled
                                         && samples.settings.profile !== Ui.EffectSettings.Off ? 0.55 : 1)
                persistenceKey: samples.frameIndex
                persistenceSource: trace
                Accessible.role: Accessible.Graphic
                Accessible.name: qsTr("Signal waveform")

                Ui.UiGrid {
                    anchors.fill: parent
                    theme: samples.theme
                    settings: instrumentGrid
                    anchored: true
                    lineColor: samples.theme.signalBorder
                    opacity: 0.9
                }

                Canvas {
                    id: trace

                    anchors.fill: parent
                    anchors.margins: 6

                    readonly property int frame: samples.frameIndex
                    readonly property color ink: samples.theme.focus
                    readonly property color bars: samples.theme.signalBars
                    readonly property color guide: samples.theme.panelBorder

                    function amplitude(sample: int): real {
                        const phase = sample * 0.105 + frame * 1.75
                        return height * 0.46 * (0.65 * Math.sin(phase) + 0.22 * Math.sin(2.6 * phase))
                    }

                    onFrameChanged: requestPaint()
                    onInkChanged: requestPaint()
                    onBarsChanged: requestPaint()
                    onGuideChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()

                    onPaint: {
                        const pen = getContext("2d")
                        const center = height / 2
                        const count = 120
                        pen.reset()
                        pen.fillStyle = Qt.alpha(guide, 0.7)
                        pen.fillRect(0, Math.floor(center), width, 1)
                        pen.fillStyle = Qt.alpha(bars, 0.55)
                        for (let sample = 0; sample <= count; sample += 2) {
                            const magnitude = Math.abs(amplitude(sample))
                            pen.fillRect(width * sample / count, center - magnitude, 1, 2 * magnitude)
                        }
                        pen.strokeStyle = ink
                        pen.lineWidth = 1.4
                        pen.lineJoin = "round"
                        pen.beginPath()
                        pen.moveTo(0, center + amplitude(0))
                        for (let sample = 1; sample <= count; ++sample)
                            pen.lineTo(width * sample / count, center + amplitude(sample))
                        pen.stroke()
                    }
                }
            }
        }
    }

    CrtPanel {
        objectName: "crtSettings"
        title: qsTr("CRT settings")

        headerTools: RowLayout {
            spacing: 12

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("CRT")
                Accessible.name: qsTr("Enable CRT")
                checked: samples.settings.crtEnabled
                onToggled: samples.settings.crtEnabled = checked
            }

            Ui.UiSwitch {
                theme: samples.theme
                text: qsTr("Panel CRT")
                checked: samples.settings.panelCrtEnabled
                onToggled: samples.settings.panelCrtEnabled = checked
            }
        }

        GridLayout {
            width: parent.width
            columns: width >= 900 ? 2 : 1
            columnSpacing: 28
            rowSpacing: 8

            GridLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                columns: width >= 630 ? 5 : 4
                columnSpacing: 12
                rowSpacing: 0

                Repeater {
                    model: [
                        { label: qsTr("Scanlines"), effect: "scan", setting: "crtScanlinesEnabled" },
                        { label: qsTr("Rolling band"), effect: "roll", setting: "crtRollingBandEnabled" },
                        { label: qsTr("HSync"), effect: "hsync", setting: "hsyncEnabled" },
                        { label: qsTr("Idle interference"), effect: "idle", setting: "crtIdleInterferenceEnabled" },
                        { label: qsTr("Flicker"), effect: "flicker", setting: "crtFlickerEnabled" },
                        { label: qsTr("Afterglow"), effect: "persistence", setting: "persistenceEnabled" },
                        { label: qsTr("Raster build"), effect: "raster", setting: "rasterBuildEnabled" },
                        { label: qsTr("Scan beam"), effect: "beam", setting: "scanBeamEnabled" },
                        { label: qsTr("Shadow mask"), effect: "mask", setting: "shadowMaskEnabled" },
                        { label: qsTr("Colour fringing"), effect: "fringing", setting: "colourFringingEnabled" }
                    ]

                    delegate: Ui.UiSwitch {
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        theme: samples.theme
                        text: modelData.label
                        enabled: samples.settings.supportsCrtEffect(samples.theme.family, modelData.effect)
                        checked: samples.settings[modelData.setting]
                        onToggled: samples.settings[modelData.setting] = checked
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 0

                Repeater {
                    model: [
                        { label: qsTr("CRT strength"), setting: "crtStrength", maximum: 1.5 },
                        { label: qsTr("Panel amount"), setting: "panelCrtShare", maximum: 2 },
                        { label: qsTr("Afterglow amount"), setting: "persistenceStrength", maximum: 1.5,
                          effect: "persistence" }
                    ]

                    delegate: RowLayout {
                        id: row

                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 8
                        enabled: !modelData.effect
                                 || samples.settings.supportsCrtEffect(samples.theme.family, modelData.effect)

                        Text {
                            Layout.preferredWidth: 120
                            color: samples.theme.text
                            font.family: samples.theme.fontFamily
                            font.pixelSize: samples.theme.fontSize
                            text: row.modelData.label
                            elide: Text.ElideRight
                            Accessible.ignored: true
                        }

                        Ui.UiSlider {
                            id: slider

                            Layout.fillWidth: true
                            Layout.minimumWidth: 80
                            implicitHeight: 22
                            padding: 0
                            theme: samples.theme
                            Accessible.name: row.modelData.label
                            from: 0
                            to: row.modelData.maximum
                            stepSize: 0.05
                            snapMode: Controls.Slider.NoSnap
                            value: samples.settings[row.modelData.setting]
                            onMoved: samples.settings[row.modelData.setting] = value

                            background: Item {
                                Rectangle {
                                    id: track

                                    anchors.centerIn: parent
                                    width: parent.width - 14
                                    height: 4
                                    radius: 2
                                    color: samples.theme.fieldSurface
                                    border.color: samples.theme.fieldBorder

                                    Rectangle {
                                        x: slider.mirrored ? track.width - width : 0
                                        width: track.width * slider.position
                                        height: track.height
                                        radius: track.radius
                                        color: samples.theme.accent
                                    }
                                }
                            }

                            handle: Rectangle {
                                id: thumb

                                x: slider.visualPosition * (slider.width - width)
                                y: (slider.height - height) / 2
                                implicitWidth: 14
                                implicitHeight: 14
                                radius: 7
                                color: slider.pressed || slider.hovered ? samples.theme.accent : samples.theme.text
                                border.color: samples.theme.background

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.margins: -3
                                    radius: thumb.radius + 3
                                    visible: slider.visualFocus
                                    color: "transparent"
                                    border.color: samples.theme.accent
                                }
                            }
                        }

                        Text {
                            Layout.preferredWidth: 44
                            horizontalAlignment: Text.AlignRight
                            color: samples.theme.text
                            font.family: samples.theme.fontFamily
                            font.pixelSize: samples.theme.fontSize
                            text: slider.value.toFixed(2)
                            Accessible.ignored: true
                        }
                    }
                }
            }
        }
    }
}
