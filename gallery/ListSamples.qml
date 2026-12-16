pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

RowLayout {
    id: samples

    required property Ui.Theme theme
    property string lastOpened: ""
    spacing: 20

    ListModel {
        id: events

        ListElement { label: qsTr("Session started"); time: "09:04" }
        ListElement { label: qsTr("Runtime configured"); time: "09:06" }
        ListElement { label: qsTr("Configuration updated"); time: "09:08" }
        ListElement { label: qsTr("Connection restored"); time: "09:12" }
        ListElement { label: qsTr("Telemetry received"); time: "09:17" }
        ListElement { label: qsTr("Report generated"); time: "09:21" }
        ListElement { label: qsTr("Session state saved"); time: "09:24" }
    }

    component Label: Text {
        color: samples.theme.text
        font.family: samples.theme.fontFamily
        font.pixelSize: 14
        Accessible.ignored: true
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 520
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                id: recentLabel
                text: qsTr("Recent events")
            }

            Text {
                Layout.fillWidth: true
                text: samples.lastOpened
                color: samples.theme.textSecondary
                font.family: samples.theme.fontFamily
                font.pixelSize: 12
                horizontalAlignment: Text.AlignRight
                elide: Text.ElideRight
            }
        }

        Ui.UiListView {
            Layout.fillWidth: true
            theme: samples.theme
            model: events
            textRole: "label"
            detailRole: "time"
            Accessible.name: recentLabel.text
            onActivated: index => samples.lastOpened = qsTr("Opened %1").arg(events.get(index).label)
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.preferredWidth: 260
        spacing: 8

        Label {
            id: unreadLabel
            text: qsTr("Unread events")
        }

        Ui.UiListView {
            Layout.fillWidth: true
            theme: samples.theme
            model: []
            emptyText: qsTr("No unread events")
            Accessible.name: unreadLabel.text
        }
    }
}
