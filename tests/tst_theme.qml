import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    id: test

    name: "Theme"
    when: windowShown
    visible: true
    width: 400
    height: 200

    property string family: "blue"
    property var app: ({})

    Ui.Theme {
        id: first
        family: test.family
        application: test.app
        local: ({ focus: "#FFE2A8", spacing: 0 })
    }

    Ui.Theme {
        id: sibling
        family: test.family
        application: test.app
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        color: first.surface

        Ui.UiButton {
            id: button
            x: 20
            y: 20
            theme: first
            text: "Run"
        }

        Ui.UiButton {
            id: nextButton
            x: 120
            y: 20
            theme: sibling
            text: "Next"
        }
    }

    SignalSpy {
        id: clicked
        target: button
        signalName: "clicked"
    }

    function init() {
        family = "blue"
        app = ({})
        button.enabled = true
        clicked.clear()
    }

    function test_resolution_and_updates() {
        compare(first.spacing, 0)
        compare(first.focus.toString(), "#ffe2a8")
        compare(sibling.accent.toString(), "#7fa9ff")
        family = "constructor"
        compare(sibling.accent.toString(), "#7fa9ff")
        family = "green"
        compare(sibling.accent.toString(), "#86f0a8")
        compare(sibling.focus.toString(), "#c8ffd6")
        compare(first.focus.toString(), "#ffe2a8")
        app = ({ accent: "#ffffff", spacing: 16 })
        compare(first.accent.toString(), "#ffffff")
        compare(first.spacing, 0)
        compare(sibling.spacing, 16)
    }

    function test_neutral_family() {
        family = "neutral"
        compare(sibling.accent.toString(), "#a1b8bb")
        compare(sibling.focus.toString(), "#c5d5d8")
        compare(first.focus.toString(), "#ffe2a8")
        compare(sibling.buttonPrimary.toString(), "#425d63")
        compare(sibling.switchCheckedThumb.toString(), "#e2ecee")
        compare(sibling.tabSelectedFill.toString(), "#304b52")
        compare(sibling.listSelectedFill.toString(), "#e620343a")
        compare(sibling.info.toString(), "#7fa9ff")
    }

    function test_keyboard_and_rendered_states() {
        button.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(nextButton.visualFocus)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        verify(button.visualFocus)
        const focused = grabImage(panel)
        compare(focused.pixel(40, 18), first.focus)
        compare(focused.pixel(40, 16), first.background)
        compare(focused.pixel(40, 19), first.background)

        keyPress(Qt.Key_Space)
        verify(button.down)
        compare(grabImage(panel).pixel(30, 25), first.buttonPressed)
        compare(clicked.count, 0)
        keyRelease(Qt.Key_Space)
        verify(!button.down)
        compare(clicked.count, 1)

        button.enabled = false
        nextButton.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(!button.activeFocus)
        keyClick(Qt.Key_Space)
        compare(clicked.count, 1)
        compare(grabImage(panel).pixel(30, 25), first.disabledSurface)
    }
}
