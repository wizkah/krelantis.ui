pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

RowLayout {
    id: samples

    required property Ui.Theme theme
    spacing: 20

    component Page: Rectangle {
        id: page

        required property string heading
        required property string description

        Layout.fillWidth: true
        implicitHeight: summary.implicitHeight + 28
        color: samples.theme.surface
        radius: samples.theme.radius

        ColumnLayout {
            id: summary

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 14
            spacing: 6

            Text {
                text: page.heading
                color: samples.theme.text
                font.family: samples.theme.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Text {
                Layout.fillWidth: true
                text: page.description
                color: samples.theme.textSecondary
                font.family: samples.theme.fontFamily
                font.pixelSize: 13
                wrapMode: Text.Wrap
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 400
        Layout.alignment: Qt.AlignTop
        spacing: 8

        Ui.UiTabBar {
            id: tabs

            Layout.fillWidth: true
            theme: samples.theme
            Accessible.name: qsTr("Workspace tabs")
            model: [
                { label: qsTr("Overview"), description: qsTr("Workspace activity and recent changes.") },
                { label: qsTr("Metrics"), description: qsTr("Runtime measurements for the current session.") },
                { label: qsTr("Logs"), enabled: false }
            ]
        }

        Page {
            heading: tabs.model[tabs.currentIndex]?.label ?? ""
            description: tabs.model[tabs.currentIndex]?.description ?? ""
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 400
        Layout.alignment: Qt.AlignTop
        spacing: 8

        Ui.UiTabBar {
            id: sidebar

            Layout.alignment: Qt.AlignTop
            Layout.preferredWidth: 125
            orientation: Qt.Vertical
            theme: samples.theme
            Accessible.name: qsTr("Settings navigation")
            model: [
                { label: qsTr("General"), description: qsTr("Language and startup preferences.") },
                { label: qsTr("Appearance"), description: qsTr("Colour family and display preferences.") },
                { label: qsTr("Advanced"), enabled: false }
            ]
        }

        Page {
            Layout.fillHeight: true
            heading: sidebar.model[sidebar.currentIndex]?.label ?? ""
            description: sidebar.model[sidebar.currentIndex]?.description ?? ""
        }
    }
}
