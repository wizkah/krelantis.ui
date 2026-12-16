import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Rectangle {
    id: panel

    required property Ui.Theme theme
    required property string title
    signal activated(string action)

    implicitWidth: content.implicitWidth + 40
    implicitHeight: content.implicitHeight + 40
    color: panel.theme.surface
    radius: panel.theme.radius

    ColumnLayout {
        id: content
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 20
        spacing: 12

        Text {
            text: panel.title
            color: panel.theme.text
            font.family: panel.theme.fontFamily
            font.pixelSize: 19
            font.weight: Font.DemiBold
        }

        RowLayout {
            spacing: 8

            Rectangle {
                implicitWidth: 16
                implicitHeight: 16
                color: panel.theme.focus
            }

            Text {
                text: qsTr("Focus: %1").arg(panel.theme.focus.toString().toUpperCase())
                color: panel.theme.text
                font.family: panel.theme.fontFamily
                font.pixelSize: 14
            }
        }

        RowLayout {
            spacing: 8

            Row {
                spacing: panel.theme.spacing

                Rectangle {
                    width: 16
                    height: 12
                    color: panel.theme.accent
                }

                Rectangle {
                    width: 16
                    height: 12
                    color: panel.theme.accent
                }
            }

            Text {
                text: qsTr("Spacing: %1 px").arg(panel.theme.spacing)
                color: panel.theme.text
                font.family: panel.theme.fontFamily
                font.pixelSize: 14
            }
        }

        RowLayout {
            spacing: 12

            Ui.UiButton {
                theme: panel.theme
                text: qsTr("Primary")
                primary: true
                onClicked: panel.activated(text)
            }

            Ui.UiButton {
                theme: panel.theme
                text: qsTr("Secondary")
                onClicked: panel.activated(text)
            }

            Ui.UiButton {
                theme: panel.theme
                text: qsTr("Disabled")
                enabled: false
            }
        }
    }
}
