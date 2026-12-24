import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "ToggleButton"
    when: windowShown
    visible: true
    width: 320
    height: 120

    Ui.Theme { id: theme }

    Ui.UiToggleButton {
        id: toggle
        x: 20
        y: 20
        theme: theme
        text: "Clear view"
    }

    SignalSpy {
        id: toggled
        target: toggle
        signalName: "toggled"
    }

    function init() {
        toggle.checked = false
        toggled.clear()
    }

    function test_clickKeepsTheState() {
        const thumb = findChild(toggle, "thumb")
        const off = thumb.x
        mouseClick(toggle)
        verify(toggle.checked)
        verify(thumb.x > off)
        mouseClick(toggle)
        verify(!toggle.checked)
        compare(thumb.x, off)
        compare(toggled.count, 2)
    }

    function test_spaceToggles() {
        toggle.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Space)
        verify(toggle.checked)
    }
}
