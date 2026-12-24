pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: samples

    title: qsTr("Symbols and touch sizes")

    Ui.Theme {
        id: touch

        family: samples.theme.family
        effects: samples.theme.effects
        local: ({ minimumTargetSize: 44 })
    }

    ColumnLayout {
        width: parent.width
        spacing: samples.theme.spacing * 2

        Flow {
            Layout.fillWidth: true
            spacing: samples.theme.spacing * 2

            Repeater {
                model: catalogue.names

                Ui.UiSymbol {
                    required property string modelData

                    theme: samples.theme
                    name: modelData
                    description: modelData
                }
            }
        }

        // Supplies the list of available names.
        Ui.UiSymbol {
            id: catalogue

            theme: samples.theme
            visible: false
        }

        Flow {
            Layout.fillWidth: true
            spacing: samples.theme.spacing

            Ui.UiButton {
                theme: samples.theme
                text: qsTr("Search")
                symbol: "search"
            }

            Ui.UiButton {
                theme: samples.theme
                text: qsTr("Chamfered")
                symbol: "check"
                chamfered: true
                primary: true
            }

            Ui.UiButton {
                theme: touch
                text: qsTr("Start timer")
                symbol: "timer"
                chamfered: true
                primary: true
            }

            Ui.UiButton {
                theme: touch
                text: qsTr("Settings")
                symbol: "settings"
                display: AbstractButton.IconOnly
            }

            Ui.UiButton {
                theme: touch
                text: qsTr("Offline")
                symbol: "offline"
                enabled: false
            }
        }

        Ui.UiTabBar {
            Layout.preferredWidth: 390
            theme: touch
            fill: true
            display: AbstractButton.TextUnderIcon
            Accessible.name: qsTr("Bottom navigation")
            model: [
                { label: qsTr("Today"), symbol: "home" },
                { label: qsTr("Library"), symbol: "book" },
                { label: qsTr("Plan"), symbol: "calendar" },
                { label: qsTr("History"), symbol: "history" }
            ]
        }
    }
}
