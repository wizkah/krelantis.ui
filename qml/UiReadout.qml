pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "Tokens.js" as Tokens

// A measured value with its unit and an optional level. The host formats the number.
ColumnLayout {
    id: readout
    enum Size { Compact, Large }

    required property Theme theme
    required property string label
    required property string value
    property string unit: ""
    property string detail: ""
    property int size: UiReadout.Compact
    // Position of the value within its range, 0..1. NaN hides the level display.
    property real level: NaN
    property real warnAt: 1

    readonly property bool large: size === UiReadout.Large
    readonly property bool warning: meter.visible && meter.warning

    spacing: theme.spacing / 2
    Accessible.role: Accessible.StaticText
    Accessible.name: qsTr("%1: %2").arg(label).arg(unit.length > 0 ? qsTr("%1 %2").arg(value).arg(unit) : value)
    Accessible.description: warning ? qsTr("Above warning level") : detail

    GridLayout {
        Layout.fillWidth: true
        columns: readout.large ? 1 : 2
        columnSpacing: readout.theme.spacing
        rowSpacing: 0

        Text {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignBaseline
            text: readout.label
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            color: readout.enabled ? readout.theme.textSecondary : readout.theme.disabledText
            font.family: readout.theme.fontFamily
            font.pixelSize: Math.max(1, readout.theme.fontSize - 2)
            font.capitalization: Font.AllUppercase
            font.letterSpacing: 1.2
            Accessible.ignored: true
        }

        RowLayout {
            Layout.alignment: (readout.large ? Qt.AlignLeft : Qt.AlignRight) | Qt.AlignBaseline
            spacing: readout.theme.spacing / 2
            baselineOffset: number.y + number.baselineOffset

            // Shape cue for the warning state.
            Text {
                Layout.alignment: Qt.AlignVCenter
                visible: readout.warning
                text: "▲"
                color: readout.theme.readoutText
                font.pixelSize: readout.theme.fontSize - 2
                Accessible.ignored: true
            }

            EmissiveText {
                id: number
                theme: readout.theme
                text: readout.value
                textFormat: Text.PlainText
                emission: readout.large ? 1 : 0.8
                streakAllowed: readout.large
                color: readout.enabled ? readout.theme.readoutText : readout.theme.disabledText
                baselineOffset: metrics.ascent
                font.family: readout.theme.monoFontFamily
                font.pixelSize: readout.large ? readout.theme.fontSize * 3 : readout.theme.fontSize + 3
                font.features: ({ "tnum": 1 })

                FontMetrics { id: metrics; font: number.font }
            }

            Text {
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: readout.large ? readout.theme.spacing : 1
                visible: readout.unit.length > 0
                text: readout.unit
                textFormat: Text.PlainText
                color: readout.enabled ? readout.theme.textSecondary : readout.theme.disabledText
                font.family: readout.theme.monoFontFamily
                font.pixelSize: Math.max(1, readout.theme.fontSize - 1)
                Accessible.ignored: true
            }
        }
    }

    UiSegmentMeter {
        id: meter
        Layout.fillWidth: true
        Layout.preferredHeight: readout.large ? 10 : 7
        visible: Number.isFinite(readout.level)
        theme: readout.theme
        value: Tokens.bounded(readout.level, 0, 1)
        warnAt: readout.warnAt
        segments: Math.max(8, Math.min(32, Math.floor(readout.width / 9)))
        Accessible.ignored: true
    }

    Text {
        Layout.fillWidth: true
        visible: readout.detail.length > 0
        text: readout.detail
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: readout.enabled ? readout.theme.textSecondary : readout.theme.disabledText
        font.family: readout.theme.monoFontFamily
        font.pixelSize: Math.max(1, readout.theme.fontSize - 2)
        Accessible.ignored: true
    }
}
