import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "LedAndMenu"
    when: windowShown
    visible: true
    width: 360
    height: 300

    Ui.Theme { id: theme }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.surface

        Ui.UiStatusLed {
            id: led
            x: 20
            y: 20
            width: 48
            height: 48
            theme: theme
            text: "Mail"
        }

        Item {
            id: host
            x: 100
            y: 20
            width: 200
            height: 40

            Ui.UiMenu {
                id: menu
                theme: theme
                title: "Actions"

                Ui.UiMenuItem { id: first; theme: theme; text: "First" }
                Ui.UiMenuItem { id: blocked; theme: theme; text: "Blocked"; enabled: false }
                Ui.UiMenuSeparator { theme: theme }
                Ui.UiMenuItem { id: toggle; theme: theme; text: "Toggle"; checkable: true }
            }
        }
    }

    SignalSpy { id: firstSpy; target: first; signalName: "triggered" }
    SignalSpy { id: blockedSpy; target: blocked; signalName: "triggered" }

    function init() {
        theme.family = "blue"
        led.state = Ui.UiStatusLed.Inactive
        led.enabled = true
        firstSpy.clear()
        blockedSpy.clear()
        toggle.checked = false
        menu.close()
    }

    // The shape alone separates the states: sample the left and right half of the marker.
    function isMarked(x, y) {
        return grabImage(scene).pixel(x, y) !== theme.surface
    }

    function test_state_shapes_differ_without_colour() {
        const left = 20 + 18
        const right = 20 + 30
        const middle = 20 + 24

        led.state = Ui.UiStatusLed.Inactive
        tryVerify(() => !isMarked(left, middle) && !isMarked(right, middle))

        led.state = Ui.UiStatusLed.Standby
        tryVerify(() => isMarked(left, middle))
        verify(!isMarked(right, middle))

        led.state = Ui.UiStatusLed.Active
        tryVerify(() => isMarked(left, middle) && isMarked(right, middle))
    }

    function test_led_names_state_for_assistive_technology() {
        compare(led.Accessible.name, "Mail")
        compare(led.Accessible.description, "Inactive")
        led.state = Ui.UiStatusLed.Standby
        compare(led.Accessible.description, "Standby")
        led.state = Ui.UiStatusLed.Active
        compare(led.Accessible.description, "Active")
    }

    function test_disabled_led_uses_disabled_colour() {
        led.state = Ui.UiStatusLed.Active
        compare(led.markColor, theme.success)
        led.enabled = false
        compare(led.markColor, theme.disabledText)
    }

    function test_keyboard_chooses_an_entry() {
        menu.popup(host, 0, 0)
        tryVerify(() => menu.visible)
        keyClick(Qt.Key_Down)
        keyClick(Qt.Key_Return)
        compare(firstSpy.count, 1)
        tryVerify(() => !menu.visible)
    }

    function test_disabled_entry_cannot_be_chosen() {
        menu.popup(host, 0, 0)
        tryVerify(() => menu.visible)
        mouseClick(blocked)
        compare(blockedSpy.count, 0)
        verify(menu.visible)
        keyClick(Qt.Key_Escape)
        tryVerify(() => !menu.visible)
    }

    function test_checkable_entry_toggles() {
        menu.popup(host, 0, 0)
        tryVerify(() => menu.visible)
        mouseClick(toggle)
        verify(toggle.checked)
        tryVerify(() => !menu.visible)
    }

    function test_mark_room_only_with_checkable_entries() {
        const withMark = first.leftPadding
        toggle.checkable = false
        tryVerify(() => first.leftPadding < withMark)
        toggle.checkable = true
        tryCompare(first, "leftPadding", withMark)
    }

    function test_every_entry_fits_inside_the_menu() {
        menu.popup(host, 0, 0)
        tryVerify(() => menu.visible)
        const view = menu.contentItem
        const last = menu.itemAt(menu.count - 1)
        tryVerify(() => last.mapToItem(view, 0, last.height).y <= view.height)
        compare(view.height, menu.entriesHeight)
        menu.close()
    }
}
