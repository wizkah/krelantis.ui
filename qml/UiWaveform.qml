pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "Tokens.js" as Tokens

// Live waveform: symmetric amplitude bars behind a sharp trace. Display only.
Item {
    id: wave

    required property Theme theme
    required property string label
    // Values from -1 to 1, oldest first; the host replaces the whole array.
    property var samples: []
    // Afterglow relative to the colour family: 1 is its own, larger values make longer trails.
    property real persistenceScale: 1

    readonly property real mid: height / 2
    readonly property real reach: Math.max(0, height / 2 - 6)

    implicitWidth: 320
    implicitHeight: 140
    Accessible.role: Accessible.Chart
    Accessible.name: label

    function sampleAt(index: int): real {
        const value = samples[index]
        return Number.isFinite(value) ? Tokens.bounded(value, -1, 1) : 0
    }

    function xAt(index: int): real {
        return 6 + index / Math.max(1, samples.length - 1) * (width - 12)
    }

    function trace(): var {
        const points = []
        for (let i = 0; i < samples.length; ++i)
            points.push(Qt.point(xAt(i), mid - sampleAt(i) * reach))
        return points
    }

    function bars(): var {
        const result = []
        for (let i = 0; i < samples.length; i += 2) {
            const amplitude = Math.abs(sampleAt(i)) * reach
            if (amplitude > 0.5)
                result.push([Qt.point(xAt(i), mid - amplitude), Qt.point(xAt(i), mid + amplitude)])
        }
        return result
    }

    InstrumentFrame {
        anchors.fill: parent
        theme: wave.theme
        persistenceKey: wave.samples
        persistenceScale: wave.persistenceScale

        Repeater {
            model: Math.max(0, Math.floor(wave.width / 24))

            Rectangle {
                required property int index
                x: (index + 1) * 24
                width: 1
                height: wave.height
                color: Qt.alpha(wave.theme.signalBars, 0.14)
            }
        }

        Rectangle {
            y: wave.mid - 1
            width: wave.width
            height: 1
            color: Qt.alpha(wave.theme.signalBars, 0.5)
        }

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: Qt.alpha(wave.theme.signalBars, 0.6)
                strokeWidth: 1
                fillColor: "transparent"
                PathMultiline { paths: wave.bars() }
            }
            ShapePath {
                strokeColor: wave.enabled ? wave.theme.readoutText : wave.theme.disabledText
                strokeWidth: 1.4
                joinStyle: ShapePath.RoundJoin
                fillColor: "transparent"
                PathPolyline { path: wave.trace() }
            }
        }
    }

    Text {
        x: 10
        y: 8
        text: wave.label
        textFormat: Text.PlainText
        color: wave.theme.textSecondary
        font.family: wave.theme.fontFamily
        font.pixelSize: Math.max(1, wave.theme.fontSize - 2)
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.2
        Accessible.ignored: true
    }
}
