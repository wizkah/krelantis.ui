pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiButton {
    id: opener

    text: qsTr("Open dialog")
    onClicked: confirmation.open()

    Ui.UiDialog {
        id: confirmation
        theme: opener.theme
        title: qsTr("Restore defaults?")
        subtitle: qsTr("Session notifications")
        onOpened: cancelButton.forceActiveFocus(Qt.TabFocusReason)

        ColumnLayout {
            width: parent.width
            spacing: 2 * confirmation.theme.spacing

            Text {
                Layout.fillWidth: true
                Layout.preferredWidth: 300
                text: qsTr("Restoring the session defaults will turn notifications back on.")
                wrapMode: Text.Wrap
                color: confirmation.theme.text
                font.family: confirmation.theme.fontFamily
                font.pixelSize: confirmation.theme.fontSize
            }

            RowLayout {
                Layout.alignment: Qt.AlignRight
                spacing: confirmation.theme.spacing

                Ui.UiButton {
                    id: cancelButton
                    theme: confirmation.theme
                    text: qsTr("Cancel")
                    onClicked: confirmation.reject()
                }

                Ui.UiButton {
                    theme: confirmation.theme
                    text: qsTr("Restore defaults")
                    primary: true
                    onClicked: confirmation.accept()
                }
            }
        }
    }
}
