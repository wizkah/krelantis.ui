pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// Shared face of the signal instruments: tinted field, hairline border and corner brackets.
// Content is drawn on a signal surface, so host effects reach the display but not surrounding labels.
Item {
    id: frame

    required property Theme theme
    default property alias content: surface.content
    property alias persistenceKey: surface.persistenceKey
    property alias persistenceScale: surface.persistenceScale
    readonly property real bracket: Math.min(10, width / 4, height / 4)

    Rectangle {
        anchors.fill: parent
        radius: frame.theme.radius
        color: frame.theme.signalBackground
        border.color: frame.theme.signalBorder
    }

    UiSignalSurface {
        id: surface
        // The frame is sized by its instrument, never by the content filling it.
        implicitWidth: 0
        implicitHeight: 0
        anchors.fill: parent
        anchors.margins: 1
        theme: frame.theme
    }

    Shape {
        anchors.fill: parent

        ShapePath {
            strokeColor: frame.enabled ? frame.theme.accent : frame.theme.disabledBorder
            strokeWidth: 1.5
            fillColor: "transparent"

            PathMultiline {
                paths: {
                    const w = frame.width - 0.75, h = frame.height - 0.75, a = 0.75, b = frame.bracket
                    return [
                        [Qt.point(a, b), Qt.point(a, a), Qt.point(b, a)],
                        [Qt.point(w - b, a), Qt.point(w, a), Qt.point(w, b)],
                        [Qt.point(w, h - b), Qt.point(w, h), Qt.point(w - b, h)],
                        [Qt.point(b, h), Qt.point(a, h), Qt.point(a, h - b)]
                    ]
                }
            }
        }
    }
}
