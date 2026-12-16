import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "RangeControls"
    when: windowShown
    visible: true
    width: 440
    height: 240

    Ui.Theme { id: theme }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: theme.background

        Ui.UiSlider {
            id: slider
            x: 16
            y: 16
            width: 220
            theme: theme
            from: 0
            to: 100
            stepSize: 10
            Accessible.name: "Gain"
        }

        Ui.UiSlider {
            id: verticalSlider
            x: 260
            y: 16
            theme: theme
            orientation: Qt.Vertical
            stepSize: 0.25
        }

        Ui.UiProgressBar {
            id: progress
            x: 16
            y: 80
            theme: theme
            from: 10
            to: 50
            Accessible.name: "Download"
        }
    }

    SignalSpy { id: moved; target: slider; signalName: "moved" }

    function init() {
        theme.local = ({})
        slider.enabled = true
        slider.LayoutMirroring.enabled = false
        slider.value = 50
        verticalSlider.value = 0.5
        progress.visible = true
        progress.enabled = true
        progress.LayoutMirroring.enabled = false
        progress.value = 20
        progress.indeterminate = false
        progress.reducedMotion = false
        moved.clear()
    }

    function test_slider_snaps_by_keyboard_and_pointer() {
        slider.forceActiveFocus(Qt.TabFocusReason)
        verify(slider.visualFocus)
        keyClick(Qt.Key_Right)
        compare(slider.value, 60)
        compare(moved.count, 1)

        const travel = slider.availableWidth - slider.handle.width
        const start = slider.leftPadding + slider.handle.width / 2
        mouseClick(slider, Math.round(start + 0.73 * travel), slider.height / 2)
        compare(slider.value, 70)
        mouseDrag(slider, Math.round(start + 0.7 * travel), slider.height / 2,
                  Math.round(0.3 * travel), 0)
        compare(slider.value, 100)
        keyClick(Qt.Key_Right)
        compare(slider.value, 100)
        slider.enabled = false
        mouseClick(slider, Math.round(start), slider.height / 2)
        compare(slider.value, 100)
    }

    function test_slider_axes_and_accessibility() {
        const metadata = consumerTest.accessibleMetadata(slider)
        compare(metadata.role, Accessible.Slider)
        compare(metadata.name, "Gain")

        slider.value = 0
        const left = slider.handle.x
        slider.LayoutMirroring.enabled = true
        verify(slider.handle.x > left)
        slider.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Left)
        compare(slider.value, 10)

        const middle = verticalSlider.handle.y
        verticalSlider.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Up)
        compare(verticalSlider.value, 0.75)
        verify(verticalSlider.handle.y < middle)
    }

    function test_progress_range_and_accessibility() {
        const metadata = consumerTest.accessibleMetadata(progress)
        compare(metadata.role, Accessible.ProgressBar)
        compare(metadata.name, "Download")
        verify(!progress.activeFocusOnTab)

        const fill = progress.contentItem.children[0]
        compare(fill.width, progress.availableWidth / 4)
        compare(fill.x, 0)
        progress.LayoutMirroring.enabled = true
        compare(fill.x, progress.availableWidth - fill.width)

        progress.value = 70
        compare(progress.value, 50)
        compare(fill.width, progress.availableWidth)
    }

    function test_progress_keeps_moving_with_reduced_motion() {
        const fill = progress.contentItem.children[0]
        progress.indeterminate = true
        compare(consumerTest.accessibleMetadata(progress).description, "In progress")
        const animatedX = fill.x
        tryVerify(() => fill.x !== animatedX)

        progress.reducedMotion = true
        const center = (progress.availableWidth - fill.width) / 2
        verify(fill.width > 0)
        const reducedMotionX = fill.x
        tryVerify(() => fill.x !== reducedMotionX)

        progress.visible = false
        compare(fill.x, center)
        progress.visible = true
        tryVerify(() => fill.x !== center)
        theme.local = ({ progressSweepDuration: 0 })
        compare(theme.progressSweepDuration, 1400)
        const fallbackDurationX = fill.x
        tryVerify(() => fill.x !== fallbackDurationX)
    }
}
