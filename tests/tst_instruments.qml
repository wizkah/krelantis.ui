import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Instruments"
    when: windowShown
    visible: true
    width: 640
    height: 480

    Ui.EffectSettings { id: effects }
    Ui.Theme { id: theme; effects: effects }

    Ui.UiSegmentMeter { id: segments; theme: theme; width: 200; height: 10; value: 0.5 }
    Ui.UiReadout { id: readout; y: 20; width: 180; theme: theme; label: "Temperature"; value: "46.0"; unit: "C" }
    Ui.UiVuMeter {
        id: vu
        y: 90
        width: 260
        height: 160
        theme: theme
        label: "Input"
        valueText: "20%"
        level: 0.2
        reducedMotion: true
    }
    Ui.UiCompass { id: compass; x: 280; y: 90; theme: theme; heading: 0; reducedMotion: true }
    Ui.UiChart {
        id: chart
        y: 300
        width: 400
        height: 160
        theme: theme
        capacity: 10
        sampleInterval: 1
        series: [{ name: "Signal", values: [10, 20, 30] }, { name: "Load", values: [5, NaN, 15] }]
    }

    function init() {
        segments.value = 0.5
        segments.warnAt = 1
        readout.level = NaN
        readout.warnAt = 1
        vu.level = 0.2
        compass.heading = 0
        compass.bearing = NaN
        chart.cursorAge = -1
        chart.focus = false
    }

    function test_segment_meter_bounds_and_warning() {
        segments.value = 4
        compare(segments.level, 1)
        compare(segments.litCount, segments.count)
        segments.value = NaN
        compare(segments.litCount, 0)
        segments.warnAt = 0.8
        segments.value = 0.8
        verify(!segments.warning)
        segments.value = 0.9
        verify(segments.warning)
        verify(consumerTest.accessibleMetadata(segments).description.indexOf("warning") >= 0)
    }

    function test_segment_meter_renders_the_level() {
        segments.value = 0
        verify(waitForRendering(segments))
        const empty = grabImage(segments)
        segments.value = 1
        verify(waitForRendering(segments))
        verify(!grabImage(segments).equals(empty))
    }

    function test_readout_name_and_optional_level() {
        compare(consumerTest.accessibleMetadata(readout).name, "Temperature: 46.0 C")
        const plain = readout.implicitHeight
        verify(!readout.warning)
        readout.warnAt = 0.5
        readout.level = 0.9
        verify(waitForRendering(readout))
        verify(readout.implicitHeight > plain)
        verify(readout.warning)
    }

    function test_vu_meter_follows_the_level_and_holds_the_peak() {
        vu.level = 0.9
        compare(vu.position, 0.9)
        compare(vu.peak, 0.9)
        verify(vu.warning)
        vu.level = 0.1
        compare(vu.position, 0.1)
        compare(vu.peak, 0.9)
        tryCompare(vu, "peak", 0.1, 3000)
        compare(consumerTest.accessibleMetadata(vu).name, "Input")
    }

    function test_compass_headings_data() {
        return [
            { tag: "north", heading: 0, degrees: 0, text: "000", wind: "N" },
            { tag: "east", heading: 90, degrees: 90, text: "090", wind: "E" },
            { tag: "negative", heading: -90, degrees: 270, text: "270", wind: "W" },
            { tag: "wrapped", heading: 725, degrees: 5, text: "005", wind: "N" },
            { tag: "rounds to north", heading: 359.7, degrees: 359.7, text: "000", wind: "N" },
            { tag: "invalid", heading: NaN, degrees: 0, text: "000", wind: "N" }
        ]
    }

    function test_compass_headings(data) {
        compass.heading = data.heading
        fuzzyCompare(compass.degrees, data.degrees, 0.001)
        compare(compass.headingText, data.text)
        compare(compass.wind, data.wind)
    }

    function test_compass_takes_wind_names_from_the_host() {
        compass.windNames = ["N", "NO", "O", "SO", "S", "SW", "W", "NW"]
        compass.heading = 90
        compare(compass.wind, "O")
        compass.windNames = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    }

    function test_compass_describes_the_target() {
        verify(consumerTest.accessibleMetadata(compass).description.indexOf("target") < 0)
        compass.bearing = 45
        verify(consumerTest.accessibleMetadata(compass).description.indexOf("045") >= 0)
    }

    function test_chart_leaves_gaps() {
        compare(chart.runs(0).length, 1)
        compare(chart.runs(0)[0].length, 3)
        compare(chart.runs(1).length, 2)
        compare(chart.runs(2).length, 0)
    }

    function test_chart_keyboard_cursor() {
        chart.forceActiveFocus()
        keyClick(Qt.Key_Left)
        compare(chart.cursorAge, 0)
        keyClick(Qt.Key_Left)
        compare(chart.cursorAge, 1)
        verify(consumerTest.accessibleMetadata(chart).description.indexOf("Signal 20") >= 0)
        for (let i = 0; i < 5; ++i)
            keyClick(Qt.Key_Left)
        compare(chart.cursorAge, 2)
        keyClick(Qt.Key_Right)
        compare(chart.cursorAge, 1)
        keyClick(Qt.Key_Escape)
        compare(chart.cursorAge, -1)
    }

    function test_chart_pointer_cursor() {
        mouseMove(chart, chart.plotLeft + chart.plotWidth - 1, chart.height / 2)
        tryCompare(chart, "cursorAge", 0)
        mouseMove(chart, chart.plotLeft + 1, chart.height / 2)
        tryCompare(chart, "cursorAge", -1)
    }

    function test_chart_glides_between_samples() {
        const series = chart.series
        tryCompare(chart, "lag", 0, 5000)
        chart.series = [{ name: "Signal", values: [10, 20, 30, 40] }]
        verify(chart.lag > 0.5)
        chart.forceActiveFocus()
        keyClick(Qt.Key_Left)
        compare(chart.lag, 0)
        chart.series = series
        compare(chart.lag, 0)
    }

    function test_compact_chart_has_no_cursor() {
        chart.compact = true
        chart.forceActiveFocus()
        keyClick(Qt.Key_Left)
        compare(chart.cursorAge, -1)
        chart.compact = false
    }
}
