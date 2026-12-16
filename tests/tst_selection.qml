import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Selection"
    when: windowShown
    visible: true
    width: 520
    height: 330

    Ui.Theme { id: theme }

    ListModel {
        id: modes
        ListElement { label: "Automatic"; value: "automatic" }
        ListElement { label: "When idle"; value: "idle" }
        ListElement { label: "Manual"; value: "manual" }
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        color: theme.surface

        Ui.UiButton {
            id: before
            x: 20
            y: 20
            text: "Before"
            theme: theme
        }

        Ui.UiSelect {
            id: select
            x: 20
            y: 75
            theme: theme
            model: modes
            textRole: "label"
            valueRole: "value"
            Accessible.name: "Sync mode"
        }

        Ui.UiSelect {
            id: disabledSelect
            x: 260
            y: 75
            theme: theme
            model: ["Managed"]
            enabled: false
            Accessible.name: "Account mode"
        }

        Ui.UiSelect {
            id: stringSelect
            x: 260
            y: 130
            theme: theme
            Accessible.name: "Frequency"
        }

        Ui.UiSwitch {
            id: toggle
            x: 20
            y: 215
            theme: theme
            text: "Notifications"
        }

        Ui.UiSwitch {
            id: disabledToggle
            x: 260
            y: 215
            theme: theme
            text: "Managed notifications"
            enabled: false
        }
    }

    SignalSpy {
        id: activated
        target: select
        signalName: "activated"
    }

    SignalSpy {
        id: toggled
        target: toggle
        signalName: "toggled"
    }

    function init() {
        before.forceActiveFocus()
        mouseMove(before)
        theme.family = "blue"
        modes.setProperty(1, "label", "When idle")
        select.currentIndex = 0
        stringSelect.model = ["Daily", "Weekly"]
        stringSelect.currentIndex = -1
        toggle.checked = false
        toggle.LayoutMirroring.enabled = false
        activated.clear()
        toggled.clear()
    }

    function cleanup() {
        select.popup.close()
        stringSelect.popup.close()
    }

    function test_select_keyboard() {
        keyClick(Qt.Key_Tab)
        verify(select.activeFocus)
        keyClick(Qt.Key_Space)
        tryCompare(select.popup, "visible", true)
        keyClick(Qt.Key_Down)
        compare(select.highlightedIndex, 1)
        compare(select.currentValue, "automatic")
        keyClick(Qt.Key_Return)
        tryCompare(select.popup, "visible", false)
        compare(select.currentValue, "idle")
        compare(activated.count, 1)

        keyClick(Qt.Key_Space)
        tryCompare(select.popup, "visible", true)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Escape)
        tryCompare(select.popup, "visible", false)
        compare(select.currentIndex, 1)
        compare(activated.count, 1)

        keyClick(Qt.Key_Tab)
        verify(stringSelect.activeFocus)
        mouseClick(disabledSelect)
        verify(!disabledSelect.popup.visible)
        verify(!disabledSelect.activeFocus)
    }

    function test_select_models_and_pointer() {
        compare(stringSelect.currentIndex, -1)
        mouseClick(stringSelect)
        tryCompare(stringSelect.popup, "visible", true)
        const stringList = stringSelect.popup.contentItem
        tryVerify(() => stringList.itemAtIndex(1) !== null)
        const row = stringList.itemAtIndex(1)
        compare(row.text, "Weekly")
        mouseClick(row)
        tryCompare(stringSelect.popup, "visible", false)
        compare(stringSelect.currentText, "Weekly")

        mouseClick(select)
        tryCompare(select.popup, "visible", true)
        const roleList = select.popup.contentItem
        tryVerify(() => roleList.itemAtIndex(1) !== null)
        modes.setProperty(1, "label", "Idle only")
        tryCompare(roleList.itemAtIndex(1), "text", "Idle only")
    }

    function test_switch_interaction() {
        stringSelect.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(toggle.visualFocus)
        keyClick(Qt.Key_Space)
        verify(toggle.checked)
        compare(toggled.count, 1)
        mouseClick(toggle, toggle.width - 8, toggle.height / 2)
        verify(!toggle.checked)
        compare(toggled.count, 2)

        mouseDrag(toggle, 10, toggle.height / 2, 28, 0)
        verify(toggle.checked)
        compare(toggled.count, 3)
        toggle.LayoutMirroring.enabled = true
        compare(toggle.visualPosition, 0)
        mouseClick(disabledToggle)
        verify(!disabledToggle.checked)
        verify(!disabledToggle.activeFocus)
    }

    function test_long_dropdown_scrolls_to_selection() {
        stringSelect.model = Array.from({ length: 40 }, (_, index) => "Option " + (index + 1))
        stringSelect.currentIndex = 30
        mouseClick(stringSelect)
        tryCompare(stringSelect.popup, "visible", true)
        const list = stringSelect.popup.contentItem
        tryVerify(() => list.height > 0 && list.height < list.contentHeight)
        tryVerify(() => list.contentY > 0)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        tryCompare(stringSelect.popup, "visible", false)
        compare(stringSelect.currentText, "Option 32")
    }

    function compareCompositedTrack(actual, fill) {
        const expected = Qt.tint(theme.surface, fill)
        // The renderer rounds to 8-bit channels when compositing.
        for (const channel of ["r", "g", "b"])
            fuzzyCompare(Math.round(actual[channel] * 255), Math.round(expected[channel] * 255), 1)
    }

    function test_visual_states() {
        let image = grabImage(panel)
        compare(image.pixel(40, 75), theme.fieldBorder)
        compare(image.pixel(280, 75), theme.disabledBorder)
        compare(image.pixel(30, 228), theme.switchUncheckedThumb)
        compare(image.pixel(39, 220), theme.switchUncheckedBorder)
        compare(image.pixel(45, 228), theme.switchUncheckedThumb)
        compareCompositedTrack(image.pixel(48, 228), theme.switchUncheckedFill)
        compare(image.pixel(270, 228), theme.disabledText)
        compare(image.pixel(285, 228), theme.disabledText)
        compare(image.pixel(288, 228), theme.disabledSurface)
        keyClick(Qt.Key_Tab)
        verify(select.visualFocus)
        compare(grabImage(panel).pixel(40, 73), theme.focus)

        stringSelect.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        keyClick(Qt.Key_Space)
        theme.family = "green"
        image = grabImage(panel)
        compare(image.pixel(42, 218), theme.focus)
        compare(image.pixel(30, 228), theme.switchCheckedMark)
        compareCompositedTrack(image.pixel(32, 228), theme.switchCheckedFill)
        compare(image.pixel(39, 220), theme.accent)
        compare(image.pixel(48, 228), theme.switchCheckedThumb)

        toggle.LayoutMirroring.enabled = true
        const trackPosition = toggle.indicator.mapToItem(panel, 0, 0)
        image = grabImage(panel)
        compare(image.pixel(Math.round(trackPosition.x + 26), 228), theme.switchCheckedMark)
        compareCompositedTrack(image.pixel(Math.round(trackPosition.x + 23), 228), theme.switchCheckedFill)
    }

    function test_accessible_metadata() {
        const selection = consumerTest.accessibleMetadata(select)
        compare(selection.name, "Sync mode")
        compare(selection.role, Accessible.ComboBox)
        verify(consumerTest.accessibleMetadata(disabledSelect).disabled)

        toggle.checked = true
        const switching = consumerTest.accessibleMetadata(toggle)
        compare(switching.name, "Notifications")
        compare(switching.role, Accessible.CheckBox)
        verify(switching.checkable && switching.checked)
        verify(consumerTest.accessibleMetadata(disabledToggle).disabled)
    }
}
