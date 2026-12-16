import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Panel"
    when: windowShown
    visible: true
    width: 420
    height: 300

    Ui.Theme { id: theme }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: theme.background

        Ui.UiPanel {
            id: panel
            theme: theme
            x: 16
            y: 16
            width: 320
            title: "Session settings"
            subtitle: "Local workspace"

            headerTools: Ui.UiButton {
                id: reset
                theme: panel.theme
                text: "Reset"
                onClicked: notifications.checked = true
            }

            Ui.UiSwitch {
                id: notifications
                theme: panel.theme
                text: "Notifications"
            }
        }

        Ui.UiPanel {
            id: plain
            theme: theme
            x: 16
            y: 176

            Item {
                implicitWidth: 140
                implicitHeight: 40
            }
        }
    }

    function init() {
        theme.family = "blue"
        theme.local = ({})
        panel.enabled = true
        notifications.checked = false
        plain.title = ""
        plain.subtitle = ""
        plain.glyph = ""
    }

    function test_header_and_content_layout() {
        compare(plain.width, 140 + 2 * plain.padding)
        compare(plain.height, 40 + 2 * plain.padding)
        compare(plain.contentItem.y, plain.padding)
        plain.subtitle = "Optional subtitle"
        tryVerify(() => plain.contentItem.y > plain.padding)
        compare(plain.height, plain.contentItem.y + 40 + plain.bottomPadding)
        plain.subtitle = ""
        tryCompare(plain.contentItem, "y", plain.padding)

        verify(reset.mapToItem(panel, 0, reset.height).y < notifications.mapToItem(panel, 0, 0).y)
        compare(notifications.parent, panel.contentItem)
        compare(notifications.mapToItem(panel, 0, notifications.height).y,
                panel.height - panel.bottomPadding)
    }

    function test_grouping_and_keyboard() {
        const group = consumerTest.accessibleMetadata(panel)
        compare(group.role, Accessible.Grouping)
        compare(group.name, panel.title)
        compare(group.description, panel.subtitle)

        notifications.forceActiveFocus()
        keyClick(Qt.Key_Tab)
        verify(reset.visualFocus)
        keyClick(Qt.Key_Space)
        verify(notifications.checked)
        keyClick(Qt.Key_Tab, Qt.ShiftModifier)
        verify(notifications.visualFocus)
        keyClick(Qt.Key_Space)
        verify(!notifications.checked)

        panel.enabled = false
        verify(consumerTest.accessibleMetadata(panel).disabled)
        verify(!reset.enabled)
        verify(!notifications.enabled)
    }

    function test_optional_glyph() {
        plain.title = "Session settings"
        tryVerify(() => plain.width > 140 + 2 * plain.padding)
        const widthWithoutGlyph = plain.width
        plain.glyph = "◉"
        tryVerify(() => plain.width > widthWithoutGlyph)
        compare(consumerTest.accessibleMetadata(plain).name, plain.title)
        plain.glyph = ""
        tryCompare(plain, "width", widthWithoutGlyph)

        plain.title = ""
        plain.glyph = "◉"
        tryVerify(() => plain.contentItem.y > plain.padding)
        plain.glyph = ""
        tryCompare(plain.contentItem, "y", plain.padding)
    }

    function test_rendered_frame_data() {
        return ["blue", "green", "amber", "red", "violet", "neutral"].map(family => ({ tag: family }))
    }

    function test_rendered_frame(data) {
        theme.family = data.tag
        const frame = grabImage(backdrop)
        compare(frame.pixel(18, 18), theme.background)
        compare(frame.pixel(16 + panel.width - 3, 16 + panel.height - 3), theme.background)
        compare(frame.pixel(100, 16), theme.panelBorder)
        compare(frame.pixel(16 + panel.width - 12, 20), theme.accent)
        const surfaceY = panel.y + panel.height - panel.bottomPadding / 2
        compare(frame.pixel(176, surfaceY), theme.panelSurface)
    }

    function test_rendered_override_and_disabled_state() {
        const surfaceY = panel.y + panel.height - panel.bottomPadding / 2
        theme.local = ({ panelSurface: "#314159" })
        compare(grabImage(backdrop).pixel(176, surfaceY), theme.panelSurface)
        panel.enabled = false
        compare(grabImage(backdrop).pixel(176, surfaceY), theme.disabledSurface)
    }
}
