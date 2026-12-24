pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

// Histogram-like bars, one per value, lit from the top. Display only.
Item {
    id: spectrum

    required property Theme theme
    required property string label
    // Values from 0 to 1; the host replaces the whole array.
    property var values: []
    // Afterglow relative to the colour family: 1 is its own, larger values make longer trails.
    property real persistenceScale: 1
    property real gap: 2

    readonly property int count: values?.length ?? 0
    readonly property real labelHeight: caption.implicitHeight + 12
    readonly property real plotHeight: Math.max(0, height - labelHeight - 6)
    readonly property real barWidth: count > 0 ? (width - 16 - gap * (count - 1)) / count : 0

    implicitWidth: 320
    implicitHeight: 110
    Accessible.role: Accessible.Chart
    Accessible.name: label

    InstrumentFrame {
        anchors.fill: parent
        theme: spectrum.theme
        persistenceKey: spectrum.values
        persistenceScale: spectrum.persistenceScale

        Repeater {
            model: spectrum.count

            Rectangle {
                required property int index
                readonly property real value: Tokens.bounded(spectrum.values[index] ?? 0, 0, 1)

                objectName: "bar"
                x: 8 + index * (spectrum.barWidth + spectrum.gap)
                y: spectrum.height - 6 - height
                width: Math.max(1, spectrum.barWidth)
                height: Math.max(1, value * spectrum.plotHeight)
                gradient: Gradient {
                    GradientStop { position: 0; color: spectrum.enabled ? spectrum.theme.accent : spectrum.theme.disabledText }
                    GradientStop { position: 0.3; color: Qt.alpha(spectrum.theme.signalBars, 0.85) }
                    GradientStop { position: 1; color: Qt.alpha(spectrum.theme.signalBars, 0.3) }
                }
            }
        }

        Rectangle {
            x: 8
            y: spectrum.height - 7
            width: spectrum.width - 16
            height: 1
            color: Qt.alpha(spectrum.theme.signalBars, 0.7)
        }
    }

    Text {
        id: caption
        x: 10
        y: 8
        text: spectrum.label
        textFormat: Text.PlainText
        color: spectrum.theme.textSecondary
        font.family: spectrum.theme.fontFamily
        font.pixelSize: Math.max(1, spectrum.theme.fontSize - 2)
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.2
        Accessible.ignored: true
    }
}
