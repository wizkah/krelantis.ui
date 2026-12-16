import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Readouts"
    when: windowShown
    visible: true
    width: 400
    height: 190

    Ui.Theme { id: theme }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: theme.background

        Ui.UiStatusIndicator {
            id: status
            x: 16
            y: 16
            theme: theme
            text: "Connection degraded"
        }

        Ui.UiKeyValue {
            id: pair
            x: 16
            y: 70
            width: 100
            theme: theme
            label: "Frame time"
            value: "16.7 ms"
        }
    }

    function init() {
        status.status = Ui.UiStatusIndicator.Info
        status.enabled = true
        pair.value = "16.7 ms"
        pair.arrangement = Ui.UiKeyValue.Stacked
        pair.label = "Frame time"
        pair.width = 100
    }

    function test_status_metadata_data() {
        return [
            { tag: "info", status: Ui.UiStatusIndicator.Info, description: "Information" },
            { tag: "success", status: Ui.UiStatusIndicator.Success, description: "Success" },
            { tag: "warning", status: Ui.UiStatusIndicator.Warning, description: "Warning" },
            { tag: "error", status: Ui.UiStatusIndicator.Error, description: "Error" },
            { tag: "unknown", status: 99, description: "Information" }
        ]
    }

    function test_status_metadata(data) {
        status.status = data.status
        const metadata = consumerTest.accessibleMetadata(status)
        compare(metadata.role, Accessible.StaticText)
        compare(metadata.name, status.text)
        compare(metadata.description, data.description)
        verify(!status.activeFocusOnTab)
        status.enabled = false
        verify(consumerTest.accessibleMetadata(status).disabled)
    }

    function test_status_symbol_center_data() {
        return test_status_metadata_data().filter(data => data.tag !== "unknown")
    }

    function test_status_symbol_center(data) {
        status.status = data.status
        verify(waitForRendering(status))
        const frame = grabImage(backdrop)
        const markerSize = theme.fontSize + 8
        const centerX = status.x + (markerSize - 1) / 2
        const centerY = status.y + (markerSize - 1) / 2
        const background = frame.pixel(0, 0)
        let left = Infinity
        let right = -Infinity
        let top = Infinity
        let bottom = -Infinity
        // The middle 12 pixels contain the symbol and leave out the circle.
        for (let y = status.y + 4; y < status.y + markerSize - 4; ++y) {
            for (let x = status.x + 4; x < status.x + markerSize - 4; ++x) {
                if (frame.pixel(x, y) !== background) {
                    left = Math.min(left, x)
                    right = Math.max(right, x)
                    top = Math.min(top, y)
                    bottom = Math.max(bottom, y)
                }
            }
        }
        verify(Math.abs((left + right) / 2 - centerX) <= 1, "Horizontal symbol bounds")
        verify(Math.abs((top + bottom) / 2 - centerY) <= 1, "Vertical symbol bounds")
    }

    function test_pair_keeps_its_label_when_value_changes() {
        const metadata = consumerTest.accessibleMetadata(pair)
        compare(metadata.role, Accessible.StaticText)
        compare(metadata.name, "Frame time: 16.7 ms")
        const initialHeight = pair.height
        pair.value = "Long measurement pending"
        tryVerify(() => pair.height > initialHeight)
        compare(consumerTest.accessibleMetadata(pair).name, "Frame time: Long measurement pending")
        verify(!pair.activeFocusOnTab)
    }

    function test_inline_pair_wraps_and_keeps_right_edge() {
        pair.arrangement = Ui.UiKeyValue.Inline
        pair.width = 205
        pair.label = "Processor temperature"
        pair.value = "72 °C"
        verify(waitForPolish(pair))
        const label = pair.children[0]
        const value = pair.children[1]
        verify(label.lineCount > 1)
        verify(label.x + label.width < value.x)
        compare(value.horizontalAlignment, Text.AlignRight)
        compare(value.x + value.width, pair.width)
        const valueStart = value.x

        pair.value = "171.5 °F"
        verify(waitForPolish(pair))
        compare(value.x, valueStart)
        compare(value.x + value.width, pair.width)
        compare(consumerTest.accessibleMetadata(pair).name, "Processor temperature: 171.5 °F")
        verify(!pair.activeFocusOnTab)
    }
}
