pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "Tokens.js" as Tokens

// Needle instrument with a segmented arc and a peak marker. Display only.
Item {
    id: meter

    required property Theme theme
    required property string label
    property string valueText: ""
    property real level: 0
    property real warnAt: 0.8
    // Labels spread evenly along the scale, for example dB steps.
    property var scaleLabels: ["0", "25", "50", "75", "100"]
    property bool peakHold: true
    // Afterglow relative to the colour family: 1 is its own, larger values make longer trails.
    property real persistenceScale: 1
    property bool reducedMotion: theme.effects?.reducedMotion ?? false

    readonly property real target: Tokens.bounded(level, 0, 1)
    // Needle position after its ballistics.
    property real position: target
    property real peak: 0
    readonly property bool warning: target > warnAt

    readonly property real sweep: 96
    readonly property int segments: 30
    readonly property real pivotX: width / 2
    readonly property real pivotY: height - 14
    readonly property real radius: Math.max(24, Math.min(pivotY - 30,
                                                         (width / 2 - 18) / Math.sin(sweep / 2 * Math.PI / 180)))
    readonly property real band: Math.max(5, radius * 0.09)

    implicitWidth: 260
    implicitHeight: 160
    Accessible.role: Accessible.Indicator
    Accessible.name: label
    Accessible.description: warning ? qsTr("%1, above warning level").arg(valueText) : valueText

    // A VU meter integrates over about 300 ms and overshoots slightly.
    Behavior on position {
        enabled: !meter.reducedMotion
        NumberAnimation { duration: 300; easing.type: Easing.OutBack; easing.overshoot: 0.8 }
    }

    onPositionChanged: holdPeak()
    Component.onCompleted: holdPeak()

    function holdPeak(): void {
        const current = Tokens.bounded(position, 0, 1)
        if (current < peak)
            return
        release.stop()
        peak = current
        hold.restart()
    }

    function pointAt(fraction: real, distance: real): point {
        const angle = (fraction - 0.5) * sweep * Math.PI / 180
        return Qt.point(pivotX + Math.sin(angle) * distance, pivotY - Math.cos(angle) * distance)
    }

    function sectors(from: int, to: int): var {
        const result = []
        const gap = 0.18 / segments
        for (let i = from; i < to; ++i) {
            const a = i / segments + gap
            const b = (i + 1) / segments - gap
            const inner = radius - band
            result.push([pointAt(a, inner), pointAt(a, radius), pointAt(b, radius), pointAt(b, inner), pointAt(a, inner)])
        }
        return result
    }

    function ticks(): var {
        const result = []
        for (let i = 0; i <= 20; ++i)
            result.push([pointAt(i / 20, radius - band - 3), pointAt(i / 20, radius - band - (i % 5 === 0 ? 10 : 6))])
        return result
    }

    Timer {
        id: hold
        interval: 1200
        onTriggered: {
            if (meter.reducedMotion)
                meter.peak = Tokens.bounded(meter.position, 0, 1)
            else
                release.restart()
        }
    }

    NumberAnimation {
        id: release
        target: meter
        property: "peak"
        to: meter.target
        duration: 600
        easing.type: Easing.InQuad
    }

    InstrumentFrame {
        anchors.fill: parent
        theme: meter.theme
        persistenceKey: meter.target
        persistenceScale: meter.persistenceScale

        Shape {
            id: scale
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer

            readonly property int lit: Math.round(Tokens.bounded(meter.position, 0, 1) * meter.segments)
            readonly property int warnIndex: Math.round(Tokens.bounded(meter.warnAt, 0, 1, 1) * meter.segments)

            ShapePath {
                strokeColor: "transparent"
                fillColor: Qt.alpha(meter.theme.signalBars, 0.22)
                PathMultiline { paths: meter.sectors(scale.lit, meter.segments) }
            }
            ShapePath {
                strokeColor: "transparent"
                fillColor: meter.enabled ? meter.theme.accent : meter.theme.disabledText
                PathMultiline { paths: meter.sectors(0, Math.min(scale.lit, scale.warnIndex)) }
            }
            ShapePath {
                strokeColor: "transparent"
                fillColor: meter.enabled ? meter.theme.readoutText : meter.theme.disabledText
                PathMultiline { paths: meter.sectors(scale.warnIndex, scale.lit) }
            }
            // Warning range: a second arc outside the scale.
            ShapePath {
                strokeColor: meter.theme.readoutText
                strokeWidth: 2
                fillColor: "transparent"
                PathAngleArc {
                    centerX: meter.pivotX
                    centerY: meter.pivotY
                    radiusX: meter.radius + 4
                    radiusY: meter.radius + 4
                    startAngle: -90 + (Tokens.bounded(meter.warnAt, 0, 1, 1) - 0.5) * meter.sweep
                    sweepAngle: (1 - Tokens.bounded(meter.warnAt, 0, 1, 1)) * meter.sweep
                }
            }
            ShapePath {
                strokeColor: meter.theme.textSecondary
                strokeWidth: 1
                fillColor: "transparent"
                PathMultiline { paths: meter.ticks() }
            }
        }

        Repeater {
            model: meter.scaleLabels

            Text {
                required property int index
                required property string modelData
                readonly property point place: meter.pointAt(index / Math.max(1, meter.scaleLabels.length - 1),
                                                             meter.radius - meter.band - 19)

                x: place.x - width / 2
                y: place.y - height / 2
                visible: meter.radius > 60
                text: modelData
                color: meter.theme.textSecondary
                font.family: meter.theme.monoFontFamily
                font.pixelSize: Math.max(1, meter.theme.fontSize - 3)
                Accessible.ignored: true
            }
        }

        // Peak marker.
        Rectangle {
            readonly property point place: meter.pointAt(Tokens.bounded(meter.peak, 0, 1), meter.radius - meter.band / 2)
            x: place.x - width / 2
            y: place.y - height / 2
            width: 3
            height: meter.band + 6
            rotation: (Tokens.bounded(meter.peak, 0, 1) - 0.5) * meter.sweep
            visible: meter.peakHold && meter.enabled && meter.peak > 0
            color: meter.theme.readoutText
            antialiasing: true
        }

        Rectangle {
            id: needle
            x: meter.pivotX - width / 2
            y: meter.pivotY - height
            width: 1.5
            height: meter.radius + 2
            transformOrigin: Item.Bottom
            rotation: (Tokens.bounded(meter.position, -0.02, 1.02) - 0.5) * meter.sweep
            antialiasing: true
            gradient: Gradient {
                GradientStop { position: 0; color: meter.enabled ? meter.theme.readoutText : meter.theme.disabledText }
                GradientStop { position: 1; color: Qt.alpha(meter.theme.accent, 0.25) }
            }
        }

        Rectangle {
            x: meter.pivotX - width / 2
            y: meter.pivotY - height / 2
            width: 9
            height: 9
            rotation: 45
            color: meter.theme.signalBackground
            border.color: meter.theme.accent
            border.width: 1.5
        }
    }

    Text {
        x: 10
        y: 8
        width: meter.width - reading.implicitWidth - 28
        elide: Text.ElideRight
        text: meter.label
        textFormat: Text.PlainText
        color: meter.theme.textSecondary
        font.family: meter.theme.fontFamily
        font.pixelSize: Math.max(1, meter.theme.fontSize - 2)
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.2
        Accessible.ignored: true
    }

    EmissiveText {
        id: reading
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 6
        theme: meter.theme
        text: (meter.warning ? "▲ " : "") + meter.valueText
        textFormat: Text.PlainText
        color: meter.enabled ? meter.theme.readoutText : meter.theme.disabledText
        font.family: meter.theme.monoFontFamily
        font.pixelSize: meter.theme.fontSize + 3
        font.features: ({ "tnum": 1 })
    }
}
