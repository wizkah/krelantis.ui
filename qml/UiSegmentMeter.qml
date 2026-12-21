pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "Tokens.js" as Tokens

// Level display made of slanted segments. Segments above warnAt are outlined and brighter,
// so the warning range does not depend on a second hue.
Item {
    id: meter

    required property Theme theme
    property real value: 0
    property real warnAt: 1
    property int segments: 20

    readonly property real level: Tokens.bounded(value, 0, 1)
    readonly property int count: Math.max(1, segments)
    readonly property int litCount: Math.round(level * count)
    // First segment that belongs to the warning range.
    readonly property int warnIndex: Math.round(Tokens.bounded(warnAt, 0, 1, 1) * count)
    readonly property bool warning: litCount > warnIndex

    implicitWidth: 200
    implicitHeight: 10
    Accessible.role: Accessible.Indicator
    Accessible.description: warning ? qsTr("%1%, above warning level").arg(Math.round(level * 100))
                                    : qsTr("%1%").arg(Math.round(level * 100))

    function polygons(from: int, to: int): var {
        const gap = 2
        const slant = height * 0.45
        const step = (width - slant + gap) / count
        const result = []
        for (let i = from; i < to; ++i) {
            const x = i * step
            const w = Math.max(1, step - gap)
            result.push([Qt.point(x + slant, 0), Qt.point(x + slant + w, 0), Qt.point(x + w, height),
                         Qt.point(x, height), Qt.point(x + slant, 0)])
        }
        return result
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: Qt.alpha(meter.theme.signalBars, 0.22)
            PathMultiline { paths: meter.polygons(meter.litCount, meter.count) }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: meter.enabled ? meter.theme.accent : meter.theme.disabledText
            PathMultiline { paths: meter.polygons(0, Math.min(meter.litCount, meter.warnIndex)) }
        }
        ShapePath {
            strokeColor: meter.enabled ? meter.theme.accent : meter.theme.disabledText
            strokeWidth: 1
            fillColor: meter.enabled ? meter.theme.readoutText : meter.theme.disabledText
            PathMultiline { paths: meter.polygons(meter.warnIndex, meter.litCount) }
        }
        // Outline of the unlit warning range marks the threshold before it is reached.
        ShapePath {
            strokeColor: Qt.alpha(meter.theme.accent, 0.55)
            strokeWidth: 1
            fillColor: "transparent"
            PathMultiline { paths: meter.polygons(Math.max(meter.warnIndex, meter.litCount), meter.count) }
        }
    }
}
