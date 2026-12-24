import QtQuick
import QtQuick.Shapes
import "Symbols.js" as Symbols

// A single-colour outline symbol drawn as a vector path on a 24 x 24 grid. It is decorative unless
// `description` is set. For the icon of an application or item, use UiIcon.
Item {
    id: symbol

    required property Theme theme
    // One of `names`. An unknown name draws nothing and leaves `valid` false.
    property string name
    // SVG path data on the same grid for a symbol of the host. Takes precedence over `name`.
    property string path
    property color color: theme.accent
    // Stroke width on the grid; it scales with the symbol.
    property real strokeWidth: 1.75
    property string description

    readonly property var names: Symbols.names
    readonly property string resolvedPath: path.length > 0 ? path : Symbols.pathFor(name)
    readonly property bool valid: resolvedPath.length > 0

    implicitWidth: 24
    implicitHeight: 24
    Accessible.role: Accessible.Graphic
    Accessible.name: description
    Accessible.ignored: description.length === 0

    Shape {
        readonly property real factor: Math.min(symbol.width, symbol.height) / 24

        x: (symbol.width - 24 * factor) / 2
        y: (symbol.height - 24 * factor) / 2
        width: 24
        height: 24
        scale: factor
        transformOrigin: Item.TopLeft
        visible: symbol.valid
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "transparent"
            strokeColor: symbol.color
            strokeWidth: symbol.strokeWidth
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            PathSvg { path: symbol.resolvedPath }
        }
    }
}
