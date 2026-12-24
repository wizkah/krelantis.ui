import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "SignalDisplays"
    when: windowShown
    visible: true
    width: 360
    height: 280

    Ui.Theme { id: theme; family: "green" }

    Ui.UiWaveform {
        id: wave
        width: 320
        height: 120
        theme: theme
        label: "Waveform"
    }

    Ui.UiSpectrum {
        id: spectrum
        y: 140
        width: 320
        height: 100
        theme: theme
        label: "Spectrum"
    }

    function test_waveformStaysInsideItsFrame() {
        wave.samples = [0, 5, -5, NaN]
        const points = wave.trace()
        compare(points.length, 4)
        compare(points[1].y, wave.mid - wave.reach)
        compare(points[2].y, wave.mid + wave.reach)
        compare(points[3].y, wave.mid)
    }

    function test_spectrumShowsOneBoundedBarPerValue() {
        spectrum.values = [0, 0.5, 2]
        compare(spectrum.count, 3)
        const bar = findChild(spectrum, "bar")
        verify(bar)
        verify(spectrum.barWidth * 3 < spectrum.width)
    }
}
