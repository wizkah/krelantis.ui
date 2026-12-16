import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Navigation"
    when: windowShown
    visible: true
    width: 520
    height: 300

    Ui.Theme { id: theme }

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

        Ui.UiTabBar {
            id: tabs
            x: 20
            y: 70
            width: 340
            theme: theme
            Accessible.name: "Workspace"
            model: ["Home", { label: "Logs", enabled: false }, "Metrics"]
        }

        Ui.UiTabBar {
            id: sidebar
            x: 20
            y: 125
            theme: theme
            orientation: Qt.Vertical
            Accessible.name: "Settings"
            model: ["General", { label: "Advanced", enabled: false }, "Appearance"]
        }

        Ui.UiButton {
            id: after
            x: 20
            y: 240
            text: "After"
            theme: theme
        }
    }

    function init() {
        before.forceActiveFocus()
        mouseMove(before)
        theme.family = "blue"
        tabs.LayoutMirroring.enabled = false
        tabs.width = 340
        sidebar.height = undefined
        tabs.setCurrentIndex(0)
        sidebar.setCurrentIndex(0)
    }

    function test_current_tab_scrolls_into_view() {
        tabs.width = 110
        sidebar.height = 36
        keyClick(Qt.Key_Tab)
        keyClick(Qt.Key_End)
        compare(tabs.currentIndex, 2)
        tryVerify(() => {
            const tab = tabs.currentItem
            const left = tab.mapToItem(tabs, 0, 0).x
            return left >= 0 && left + tab.width <= tabs.width
        })

        keyClick(Qt.Key_Tab)
        keyClick(Qt.Key_Down)
        compare(sidebar.currentIndex, 2)
        tryVerify(() => {
            const tab = sidebar.currentItem
            const top = tab.mapToItem(sidebar, 0, 0).y
            return top >= 0 && top + tab.height <= sidebar.height
        })
    }

    function test_focus_without_a_selection() {
        tabs.setCurrentIndex(-1)
        keyClick(Qt.Key_Tab)
        verify(tabs.visualFocus)
        compare(grabImage(panel).pixel(tabs.x + 8, tabs.y - 2), theme.focus)
        keyClick(Qt.Key_Right)
        compare(tabs.currentIndex, 0)
    }

    function test_keyboard_navigation() {
        compare(tabs.count, 3)
        compare(sidebar.count, 3)
        keyClick(Qt.Key_Tab)
        verify(tabs.activeFocus)
        keyClick(Qt.Key_Right)
        compare(tabs.currentIndex, 2)
        keyClick(Qt.Key_Right)
        compare(tabs.currentIndex, 2)
        keyClick(Qt.Key_Home)
        compare(tabs.currentIndex, 0)
        tabs.LayoutMirroring.enabled = true
        keyClick(Qt.Key_Left)
        compare(tabs.currentIndex, 2)

        keyClick(Qt.Key_Tab)
        verify(sidebar.activeFocus)
        keyClick(Qt.Key_Down)
        compare(sidebar.currentIndex, 2)
        keyClick(Qt.Key_Up)
        compare(sidebar.currentIndex, 0)
        keyClick(Qt.Key_End)
        compare(sidebar.currentIndex, 2)
        keyClick(Qt.Key_Tab)
        verify(after.activeFocus)
    }

    function test_pointer_and_accessible_selection() {
        compare(tabs.itemAt(1).text, "Logs")
        mouseClick(tabs.itemAt(1))
        compare(tabs.currentIndex, 0)
        mouseClick(tabs.itemAt(2))
        compare(tabs.currentIndex, 2)
        verify(tabs.activeFocus)
        mouseClick(sidebar.itemAt(2))
        compare(sidebar.currentIndex, 2)

        const group = consumerTest.accessibleMetadata(tabs)
        compare(group.name, "Workspace")
        compare(group.role, Accessible.PageTabList)
        const option = consumerTest.accessibleMetadata(tabs.currentItem)
        compare(option.name, "Metrics")
        compare(option.role, Accessible.PageTab)
        verify(option.selected)
        verify(!consumerTest.accessibleMetadata(tabs.itemAt(0)).selected)
        verify(consumerTest.accessibleMetadata(tabs.itemAt(1)).disabled)
    }

    function compareCompositedFill(actual, fill) {
        const expected = Qt.tint(theme.surface, fill)
        // Framebuffer blending rounds the channels to 8 bits.
        for (const channel of ["r", "g", "b"])
            fuzzyCompare(Math.round(actual[channel] * 255), Math.round(expected[channel] * 255), 1)
    }

    function test_visual_states() {
        keyClick(Qt.Key_Tab)
        verify(tabs.visualFocus)
        const selected = tabs.currentItem
        const disabled = tabs.itemAt(1)
        let image = grabImage(panel)
        compare(image.pixel(tabs.x + selected.x + 8, tabs.y), theme.accent)
        compare(image.pixel(tabs.x + selected.x + 8, tabs.y + selected.height - 1), theme.accent)
        compare(image.pixel(tabs.x + selected.x + 8, tabs.y + 3), theme.focus)
        compare(image.pixel(tabs.x + disabled.x + 8, tabs.y + 8), theme.disabledSurface)

        keyClick(Qt.Key_Right)
        theme.family = "green"
        image = grabImage(panel)
        compare(image.pixel(tabs.x + tabs.currentItem.x + 8, tabs.y), theme.accent)
        compare(image.pixel(tabs.x + tabs.currentItem.x + 8, tabs.y + tabs.currentItem.height - 1), theme.accent)
        compare(image.pixel(tabs.x + selected.x + 8, tabs.y), theme.tabSelectedFill)
        compareCompositedFill(image.pixel(tabs.x + selected.x + 8, tabs.y + 8), theme.tabFill)
        compare(image.pixel(sidebar.x, sidebar.y + 15), theme.accent)
        compare(image.pixel(sidebar.x + sidebar.width - 1, sidebar.y + 15), theme.accent)

        mouseMove(selected)
        compareCompositedFill(grabImage(panel).pixel(tabs.x + selected.x + 8, tabs.y + 8), theme.tabHover)
    }
}
