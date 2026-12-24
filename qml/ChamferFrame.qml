import QtQuick
import QtQuick.Shapes

// A one pixel outline with cut top left and bottom right corners.
Shape {
    id: frame

    required property color fillColor
    required property color outlineColor
    readonly property real chamfer: Math.min(8, width / 4, height / 4)
    readonly property real rightEdge: width - 0.5
    readonly property real bottomEdge: height - 0.5

    preferredRendererType: Shape.CurveRenderer

    ShapePath {
        fillColor: frame.fillColor
        strokeColor: frame.outlineColor
        strokeWidth: 1
        joinStyle: ShapePath.MiterJoin
        startX: 0.5 + frame.chamfer
        startY: 0.5
        PathLine { x: frame.rightEdge; y: 0.5 }
        PathLine { x: frame.rightEdge; y: frame.bottomEdge - frame.chamfer }
        PathLine { x: frame.rightEdge - frame.chamfer; y: frame.bottomEdge }
        PathLine { x: 0.5; y: frame.bottomEdge }
        PathLine { x: 0.5; y: 0.5 + frame.chamfer }
        PathLine { x: 0.5 + frame.chamfer; y: 0.5 }
    }
}
