import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "TextField"
    when: windowShown
    visible: true
    width: 520
    height: 165

    Ui.Theme {
        id: theme
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        color: theme.surface

        Ui.UiButton {
            id: before
            x: 20
            y: 20
            theme: theme
            text: "Before"
        }

        Ui.UiTextField {
            id: editor
            x: 20
            y: 65
            theme: theme
            placeholderText: "Enter a name"
            Accessible.name: "Display name"
        }

        Ui.UiTextField {
            id: disabledEditor
            x: 250
            y: 65
            theme: theme
            text: "Fixed"
            enabled: false
            Accessible.name: "Account ID"
        }

        Ui.UiButton {
            id: after
            x: 20
            y: 115
            theme: theme
            text: "After"
        }
    }

    SignalSpy {
        id: accepted
        target: editor
        signalName: "accepted"
    }

    function init() {
        before.forceActiveFocus()
        editor.text = ""
        editor.errorText = ""
        theme.family = "blue"
        accepted.clear()
        mouseMove(before)
    }

    function test_keyboard_editing() {
        keyClick(Qt.Key_Tab)
        verify(editor.activeFocus)
        keyClick("a")
        keyClick("b")
        compare(editor.text, "ab")

        // macOS moves to the line ends with Command and the arrow keys.
        if (Qt.platform.os === "osx") {
            keyClick(Qt.Key_Left, Qt.ControlModifier)
            keyClick(Qt.Key_Right, Qt.ControlModifier | Qt.ShiftModifier)
        } else {
            keyClick(Qt.Key_Home)
            keyClick(Qt.Key_End, Qt.ShiftModifier)
        }
        compare(editor.selectedText, "ab")
        keyClick("c")
        compare(editor.text, "c")
        keyClick(Qt.Key_Return)
        compare(accepted.count, 1)

        keyClick(Qt.Key_Tab)
        verify(after.activeFocus)
        mouseClick(disabledEditor)
        verify(!disabledEditor.activeFocus)
        keyClick("x")
        compare(disabledEditor.text, "Fixed")
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        verify(editor.activeFocus)
    }

    function test_rendered_states() {
        let image = grabImage(panel)
        compare(image.pixel(40, 65), theme.fieldBorder)
        compare(image.pixel(200, 80), theme.fieldSurface)
        compare(image.pixel(270, 65), theme.disabledBorder)
        compare(image.pixel(430, 80), theme.disabledSurface)

        keyClick(Qt.Key_Tab)
        verify(editor.activeFocus)
        image = grabImage(panel)
        compare(image.pixel(40, 63), theme.focus)

        editor.errorText = "Enter at least three characters."
        theme.family = "green"
        image = grabImage(panel)
        compare(image.pixel(40, 63), theme.focus)
        compare(image.pixel(40, 65), theme.error)

        editor.errorText = ""
        compare(grabImage(panel).pixel(40, 65), theme.fieldBorder)
    }

    function test_accessible_metadata() {
        editor.errorText = "Enter at least three characters."
        const metadata = consumerTest.accessibleMetadata(editor)
        compare(metadata.role, Accessible.EditableText)
        compare(metadata.name, "Display name")
        compare(metadata.description, editor.errorText)
        verify(!metadata.disabled)
        verify(consumerTest.accessibleMetadata(disabledEditor).disabled)
    }
}
