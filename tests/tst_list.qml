import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "List"
    when: windowShown
    visible: true
    width: 520
    height: 370

    Ui.Theme { id: theme }
    ListModel { id: events }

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

        Ui.UiListView {
            id: list
            x: 20
            y: 75
            width: 290
            height: 135
            theme: theme
            model: events
            textRole: "label"
            detailRole: "detail"
            Accessible.name: "Events"
        }

        Ui.UiListView {
            id: plain
            x: 330
            y: 75
            width: 170
            height: 80
            theme: theme
            Accessible.name: "Frequencies"
        }

        Ui.UiListView {
            id: disabledList
            x: 330
            y: 175
            width: 170
            height: 80
            theme: theme
            model: ["Managed"]
            enabled: false
            Accessible.name: "Managed events"
        }

        Ui.UiButton {
            id: after
            x: 20
            y: 260
            text: "After"
            theme: theme
        }
    }

    SignalSpy {
        id: activated
        target: list
        signalName: "activated"
    }

    function init() {
        before.forceActiveFocus()
        mouseMove(before)
        theme.family = "blue"
        events.clear()
        for (let index = 0; index < 60; ++index)
            events.append({ label: "Event " + index, detail: index })
        list.currentIndex = 0
        list.positionViewAtBeginning()
        plain.textRole = ""
        plain.model = ["Daily", "Weekly"]
        activated.clear()
    }

    function test_keyboard_selection_and_activation() {
        keyClick(Qt.Key_Tab)
        verify(list.activeFocus)
        keyClick(Qt.Key_Down)
        compare(list.currentIndex, 1)
        compare(activated.count, 0)
        keyClick(Qt.Key_Return)
        compare(activated.count, 1)
        compare(activated.signalArguments[0][0], 1)
        keyClick(Qt.Key_Enter, Qt.KeypadModifier)
        compare(activated.count, 2)

        keyClick(Qt.Key_End)
        compare(list.currentItem.text, "Event 59")
        tryVerify(() => {
            const row = list.currentItem
            const top = row.mapToItem(list, 0, 0).y
            return top >= 0 && top + row.height <= list.height
        })
        keyClick(Qt.Key_Home)
        compare(list.currentItem.text, "Event 0")

        keyClick(Qt.Key_Tab)
        verify(plain.activeFocus)
        keyClick(Qt.Key_Tab)
        verify(after.activeFocus)
        mouseClick(disabledList)
        verify(!disabledList.activeFocus)
    }

    function test_pointer_and_accessible_state() {
        tryVerify(() => list.itemAtIndex(1) !== null)
        mouseClick(list.itemAtIndex(1))
        compare(list.currentIndex, 1)
        verify(list.activeFocus)
        compare(activated.count, 0)

        tryVerify(() => list.itemAtIndex(2) !== null)
        mouseDoubleClickSequence(list.itemAtIndex(2))
        compare(list.currentIndex, 2)
        compare(activated.count, 1)
        compare(activated.signalArguments[0][0], 2)

        const group = consumerTest.accessibleMetadata(list)
        compare(group.name, "Events")
        compare(group.role, Accessible.List)
        const row = consumerTest.accessibleMetadata(list.currentItem)
        compare(row.name, "Event 2")
        compare(row.description, "2")
        compare(row.role, Accessible.ListItem)
        verify(row.selected)
        verify(!consumerTest.accessibleMetadata(list.itemAtIndex(1)).selected)
    }

    function test_models_and_empty_state() {
        compare(list.currentItem.text, "Event 0")
        compare(consumerTest.accessibleMetadata(list.currentItem).description, "0")
        events.setProperty(0, "label", "Renamed event")
        tryCompare(list.currentItem, "text", "Renamed event")
        events.remove(0)
        tryVerify(() => list.currentItem?.text === "Event 1")
        compare(plain.currentItem.text, "Daily")
        plain.textRole = "title"
        plain.model = [{ title: "Hourly" }, { title: "Weekly" }]
        tryVerify(() => plain.currentItem?.text === "Hourly")

        events.clear()
        plain.model = []
        tryCompare(list, "count", 0)
        tryCompare(list, "currentItem", null)
        tryCompare(plain, "count", 0)
        keyClick(Qt.Key_Tab)
        verify(after.activeFocus)
    }

    function test_rendered_selection_and_focus() {
        let image = grabImage(panel)
        compare(image.pixel(20, 85), theme.fieldBorder)
        compare(image.pixel(22, 85), theme.accent)
        compare(image.pixel(498, 245), theme.disabledSurface)

        keyClick(Qt.Key_Tab)
        verify(list.activeFocus)
        compare(grabImage(panel).pixel(110, 75), theme.focus)
        keyClick(Qt.Key_Down)
        theme.family = "green"
        const rowPosition = list.currentItem.mapToItem(panel, 0, 0)
        image = grabImage(panel)
        compare(image.pixel(23, rowPosition.y + 8), theme.accent)
        compare(image.pixel(24, rowPosition.y + 8), theme.accent)
        compare(image.pixel(23, 85), theme.background)
    }
}
