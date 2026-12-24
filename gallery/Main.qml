pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Window {
    width: 980
    height: 760
    minimumWidth: 840
    minimumHeight: 720
    visible: true
    title: qsTr("krelantis::ui Gallery")
    color: base.background
    Component.onCompleted: effectsPage.applyProfile(Ui.EffectSettings.Cinematic)

    Ui.Theme {
        id: base
        family: familyPicker.currentValue ?? "blue"
        effects: preferences
    }

    Ui.EffectSettings { id: preferences }

    Item {
        id: backdrop
        anchors.fill: parent

        Item {
            id: lightingBackdrop
            anchors.fill: parent

            Ui.UiSceneEffects {
                anchors.fill: parent
                theme: base
                emissionSource: emission
            }

            Ui.UiGrid {
                anchors.fill: parent
                theme: base
            }

            Item {
                id: emission
                anchors.fill: parent
                visible: effectsPage.visible && !effectsPage.showingCrt
                    && (preferences.bloomEnabled || preferences.transparencyEnabled || effectsPage.showingCharacter)

                Repeater {
                    model: [0.35, 0.56, 0.78, 0.90]
                    delegate: Rectangle {
                        required property real modelData
                        x: Math.round(emission.width * modelData)
                        y: Math.round(emission.height * (effectsPage.showingCharacter ? 0.28 : 0.65))
                        width: 7
                        height: Math.round(emission.height * (effectsPage.showingCharacter ? 0.20 : 0.29))
                        radius: 3
                        color: base.accent
                    }
                }
            }
        }

        HoverHandler {
            enabled: preferences.parallaxEnabled && !preferences.reducedMotion
            onPointChanged: {
                if (hovered)
                    preferences.parallaxInput = Qt.point(2 * point.position.x / backdrop.width - 1,
                                                         2 * point.position.y / backdrop.height - 1)
            }
            onHoveredChanged: {
                if (!hovered)
                    preferences.parallaxInput = Qt.point(0, 0)
            }
        }
    }

    Ui.Theme {
        id: overridden
        family: base.family
        effects: preferences
        local: ({ focus: "#FFE2A8", spacing: 0 })
    }

    component DemoPage: Item {
        default property alias samples: body.data

        ColumnLayout {
            id: body
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: 16
        }
    }

    RowLayout {
        parent: backdrop
        anchors.fill: parent
        anchors.margins: 24
        spacing: 24

        Rectangle {
            Layout.preferredWidth: 176
            Layout.fillHeight: true
            color: base.fieldSurface
            radius: base.radius

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                Ui.UiTitle {
                    id: navigationLabel
                    Layout.fillWidth: true
                    theme: base
                    variant: Ui.UiTitle.Section
                    text: qsTr("Components")
                    subtitle: qsTr("Interactive demos")
                    Accessible.ignored: true
                }

                Ui.UiTabBar {
                    id: navigation
                    Layout.fillWidth: true
                    theme: base
                    orientation: Qt.Vertical
                    Accessible.name: navigationLabel.text
                    Accessible.description: navigationLabel.subtitle
                    model: [
                        { label: qsTr("Button"), subtitle: qsTr("Styles and theme overrides") },
                        { label: qsTr("Text field"), subtitle: qsTr("Editing and validation") },
                        { label: qsTr("Select"), subtitle: qsTr("Single-choice menus") },
                        { label: qsTr("Switch"), subtitle: qsTr("On and off states") },
                        { label: qsTr("Navigation"), subtitle: qsTr("Horizontal tabs and vertical navigation") },
                        { label: qsTr("List"), subtitle: qsTr("Scrollable single selection") },
                        { label: qsTr("Panel"), subtitle: qsTr("Headers, actions and content") },
                        { label: qsTr("Dialog"), subtitle: qsTr("Modal confirmations") },
                        { label: qsTr("Status"), subtitle: qsTr("Severity levels") },
                        { label: qsTr("Key-value"), subtitle: qsTr("Live metric values") },
                        { label: qsTr("Slider"), subtitle: qsTr("Value ranges and step sizes") },
                        { label: qsTr("Progress"), subtitle: qsTr("Known and unknown completion") },
                        { label: qsTr("Effects"), subtitle: qsTr("Grid, panel and dialog materials") },
                        { label: qsTr("Presence"), subtitle: qsTr("Compact state markers") },
                        { label: qsTr("Menu"), subtitle: qsTr("Context menus") },
                        { label: qsTr("Tooltip"), subtitle: qsTr("Hints on hover") },
                        { label: qsTr("Instruments"), subtitle: qsTr("Gauges, compass, chart and readouts") }
                    ]
                }

                Item {
                    Layout.fillHeight: true
                }

                Text {
                    id: familyLabel
                    text: qsTr("Colour family")
                    color: base.textSecondary
                    font.family: base.fontFamily
                    font.pixelSize: 13
                    Accessible.ignored: true
                }

                Ui.UiSelect {
                    id: familyPicker
                    Layout.fillWidth: true
                    Layout.preferredWidth: 148
                    theme: base
                    textRole: "label"
                    valueRole: "value"
                    Accessible.name: familyLabel.text
                    model: [
                        { label: qsTr("Blue"), value: "blue" },
                        { label: qsTr("Green"), value: "green" },
                        { label: qsTr("Amber"), value: "amber" },
                        { label: qsTr("Red"), value: "red" },
                        { label: qsTr("Violet"), value: "violet" },
                        { label: qsTr("Neutral"), value: "neutral" },
                        { label: qsTr("Teal"), value: "teal" }
                    ]
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20

            Ui.UiTitle {
                readonly property var page: navigation.model[navigation.currentIndex]

                Layout.fillWidth: true
                theme: base
                text: page?.label ?? ""
                subtitle: page?.subtitle ?? ""
            }

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: navigation.currentIndex

                DemoPage {
                    id: buttons
                    property string lastAction: ""

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            text: qsTr("Tab to focus · Space to press")
                            color: base.textSecondary
                            font.family: base.fontFamily
                            font.pixelSize: 14
                        }

                        Text {
                            Layout.fillWidth: true
                            text: buttons.lastAction
                            color: base.textSecondary
                            font.family: base.fontFamily
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignRight
                            elide: Text.ElideRight
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: width >= inherited.implicitWidth + local.implicitWidth + columnSpacing ? 2 : 1
                        columnSpacing: 16
                        rowSpacing: 12

                        ThemeSample {
                            id: inherited
                            Layout.fillWidth: true
                            title: qsTr("Inherited theme")
                            theme: base
                            onActivated: action => buttons.lastAction = qsTr("Inherited theme · %1").arg(action)
                        }

                        ThemeSample {
                            id: local
                            Layout.fillWidth: true
                            title: qsTr("Local overrides")
                            theme: overridden
                            onActivated: action => buttons.lastAction = qsTr("Local overrides · %1").arg(action)
                        }
                    }
                }

                DemoPage {
                    TextFieldSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                    HotkeySamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    SelectionSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    SwitchSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    NavigationSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                    SymbolSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    ListSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    PanelSamples {
                        Layout.fillWidth: true
                        theme: base
                        scenery: lightingBackdrop
                    }
                }

                DemoPage {
                    DialogSamples {
                        theme: base
                    }
                }

                DemoPage {
                    StatusSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    KeyValueSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    SliderSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    ProgressSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                EffectsPage {
                    id: effectsPage
                    theme: base
                    backdropSource: backdrop
                    scenery: lightingBackdrop
                }

                DemoPage {
                    LedSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                    IconSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    MenuSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    ToolTipSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }

                DemoPage {
                    InstrumentSamples {
                        Layout.fillWidth: true
                        theme: base
                    }
                }
            }
        }
    }
}
