import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "ToolTip"
    when: windowShown
    visible: true
    width: 400
    height: 240

    Ui.Theme { id: theme }

    Rectangle {
        anchors.fill: parent
        color: theme.surface

        Ui.UiButton {
            id: target
            x: 20
            y: 20
            theme: theme
            text: "Target"

            HoverHandler { id: hover }

            Ui.UiToolTip {
                id: tip
                theme: theme
                text: "A short hint"
                delay: 100
                visible: hover.hovered
            }
        }

        Ui.UiButton {
            id: corner
            x: 300
            y: 190
            theme: theme
            text: "Corner"

            Ui.UiToolTip {
                id: cornerTip
                theme: theme
                text: "A hint that is long enough to wrap onto several lines when it meets the maximum width of the tooltip"
                maximumWidth: 160
            }
        }
    }

    function init() {
        mouseMove(target, -10, -10)
        tryVerify(() => !tip.visible)
        cornerTip.close()
    }

    function test_hint_follows_hover_after_the_delay() {
        mouseMove(target, 10, 10)
        tryVerify(() => tip.visible)
        mouseMove(target, -10, -10)
        tryVerify(() => !tip.visible)
    }

    function test_hint_wraps_at_the_maximum_width() {
        const single = tip.implicitHeight
        cornerTip.open()
        tryVerify(() => cornerTip.opened)
        verify(cornerTip.width <= 160)
        verify(cornerTip.height > single)
    }

    function test_hint_stays_inside_the_window() {
        cornerTip.open()
        tryVerify(() => cornerTip.opened)
        // The content sits inside the popup's padding; measure the popup itself.
        const content = cornerTip.contentItem.mapToItem(null, 0, 0)
        const position = { x: content.x - cornerTip.leftPadding, y: content.y - cornerTip.topPadding }
        verify(position.x >= 0 && position.y >= 0)
        verify(position.x + cornerTip.width <= width)
        verify(position.y + cornerTip.height <= height)
    }

    function test_hint_exposes_its_text() {
        compare(tip.contentItem.Accessible.name, "A short hint")
        compare(tip.contentItem.Accessible.role, Accessible.ToolTip)
    }

    function overlapsParent(tooltip, control) {
        const top = tooltip.contentItem.mapToItem(control, 0, 0).y - tooltip.topPadding
        return top < control.height && top + tooltip.height > 0
    }

    function test_hint_does_not_cover_its_control() {
        mouseMove(target, 10, 10)
        tryVerify(() => tip.visible)
        tryVerify(() => tip.opened)
        verify(!overlapsParent(tip, target))
    }

    function test_hint_moves_above_the_control_without_room_below() {
        cornerTip.open()
        tryVerify(() => cornerTip.opened)
        verify(!cornerTip.below)
        verify(!overlapsParent(cornerTip, corner))
    }

    function test_control_stays_clickable_while_its_hint_shows() {
        const clicks = []
        const record = () => clicks.push(1)
        target.clicked.connect(record)
        mouseMove(target, 10, 10)
        tryVerify(() => tip.opened)
        mouseClick(target, 10, 10)
        target.clicked.disconnect(record)
        compare(clicks.length, 1)
    }
}
