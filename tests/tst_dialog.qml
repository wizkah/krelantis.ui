import QtQuick
import QtQuick.Layouts
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Dialog"
    when: windowShown
    visible: true
    width: 480
    height: 320

    Ui.Theme { id: theme }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: theme.fieldSurface

        Ui.UiButton {
            id: opener
            x: 8
            y: 8
            theme: theme
            text: "Open"
            onClicked: dialog.open()
        }

        Ui.UiDialog {
            id: dialog
            theme: theme
            title: "Confirm change"
            subtitle: "Session preferences"
            onOpened: cancel.forceActiveFocus(Qt.TabFocusReason)

            RowLayout {
                Ui.UiButton {
                    id: cancel
                    theme: dialog.theme
                    text: "Cancel"
                    onClicked: dialog.reject()
                }

                Ui.UiButton {
                    id: confirm
                    theme: dialog.theme
                    text: "Confirm"
                    primary: true
                    onClicked: dialog.accept()
                }
            }
        }
    }

    SignalSpy { id: accepted; target: dialog; signalName: "accepted" }
    SignalSpy { id: rejected; target: dialog; signalName: "rejected" }
    SignalSpy { id: opened; target: dialog; signalName: "opened" }

    function init() {
        theme.family = "blue"
        accepted.clear()
        rejected.clear()
        opened.clear()
        opener.forceActiveFocus()
        keyClick(Qt.Key_Space)
        tryCompare(dialog, "opened", true)
        tryCompare(cancel, "activeFocus", true)
    }

    function cleanup() {
        dialog.close()
        tryCompare(dialog, "visible", false)
    }

    function test_keyboard_wrap_and_escape() {
        keyClick(Qt.Key_Tab)
        verify(confirm.visualFocus)
        keyClick(Qt.Key_Tab)
        verify(cancel.visualFocus)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        verify(confirm.visualFocus)

        keyClick(Qt.Key_Escape)
        tryCompare(dialog, "visible", false)
        compare(rejected.count, 1)
        compare(accepted.count, 0)
        tryCompare(opener, "activeFocus", true)
    }

    function test_modal_pointer_and_accept() {
        mouseClick(opener)
        verify(dialog.opened)
        compare(opened.count, 1)
        verify(cancel.activeFocus)
        mouseClick(confirm)
        tryCompare(dialog, "visible", false)
        compare(accepted.count, 1)
        compare(rejected.count, 0)
        tryCompare(opener, "activeFocus", true)
    }

    function test_accessibility_and_live_surface() {
        const dialogItem = dialog.background.parent
        const metadata = consumerTest.accessibleMetadata(dialogItem)
        compare(metadata.role, Accessible.Dialog)
        compare(metadata.name, dialog.title)
        compare(metadata.description, dialog.subtitle)
        compare(dialog.x, (dialog.parent.width - dialog.width) / 2)
        compare(dialog.y, (dialog.parent.height - dialog.height) / 2)

        theme.family = "amber"
        const surface = dialog.background.mapToItem(backdrop, 10, 10)
        tryVerify(() => grabImage(backdrop).pixel(surface.x, surface.y) === theme.panelSurface)
        const topLeft = dialog.background.mapToItem(backdrop, 2, 2)
        const bottomRight = dialog.background.mapToItem(backdrop, dialog.width - 3, dialog.height - 3)
        const frame = grabImage(backdrop)
        const dimmedBackdrop = frame.pixel(1, 1)
        compare(frame.pixel(topLeft.x, topLeft.y), dimmedBackdrop)
        compare(frame.pixel(bottomRight.x, bottomRight.y), dimmedBackdrop)
    }
}
