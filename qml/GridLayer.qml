pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Loader {
    id: grid

    required property EffectSettings settings
    required property color tint
    property real chamfer: 0
    property bool anchored: false

    readonly property real spacing: Number.isFinite(settings?.gridSpacing)
        ? Math.max(6, Math.min(48, settings.gridSpacing)) : 20
    readonly property real minorOpacity: Number.isFinite(settings?.gridMinorOpacity)
        ? Math.max(0, Math.min(0.5, settings.gridMinorOpacity)) : 0
    readonly property real majorOpacity: Number.isFinite(settings?.gridMajorOpacity)
        ? Math.max(0, Math.min(0.6, settings.gridMajorOpacity)) : 0
    readonly property int majorEvery: Math.max(0, Math.min(8, settings?.gridMajorEvery ?? 0))
    readonly property bool useShader: settings?.gridMode === EffectSettings.GridGpu
        && (settings.profile === EffectSettings.Balanced || settings.profile === EffectSettings.Cinematic)
        && GraphicsInfo.shaderType === GraphicsInfo.RhiShader

    // Grid surfaces use the window's logical coordinate system without transforms.
    readonly property point origin: anchored ? Qt.point(0, 0) : Tokens.scenePosition(grid)

    active: enabled && visible && width > 2 && height > 2
        && Window.window?.visible === true && Window.visibility !== Window.Minimized
        && (settings?.gridMode === EffectSettings.GridStatic || settings?.gridMode === EffectSettings.GridGpu)
        && (minorOpacity > 0 || (majorEvery > 0 && majorOpacity > 0))
    sourceComponent: useShader ? gpuGrid : staticGrid

    Component {
        id: gpuGrid

        ShaderEffect {
            readonly property vector3d frameGeometry: Qt.vector3d(width, height, grid.chamfer)
            readonly property point origin: grid.origin
            readonly property vector3d lineParameters: Qt.vector3d(grid.spacing, grid.minorOpacity, grid.majorOpacity)
            readonly property real majorEvery: grid.majorEvery
            readonly property color tint: grid.tint
            vertexShader: "shaders/effect.vert.qsb"
            fragmentShader: "shaders/grid.frag.qsb"
        }
    }

    Component {
        id: staticGrid

        Canvas {
            id: canvas

            readonly property var parameters: [width, height, grid.origin, grid.chamfer,
                grid.spacing, grid.minorOpacity, grid.majorOpacity, grid.majorEvery, grid.tint]

            onParametersChanged: requestPaint()
            onAvailableChanged: {
                if (available)
                    requestPaint()
            }

            function appendLines(context, horizontal: bool, major: bool): void {
                const offset = horizontal ? grid.origin.y : grid.origin.x
                const limit = horizontal ? height : width
                const length = horizontal ? width : height
                const first = Math.ceil((offset - 1) / grid.spacing)
                for (let index = first; ; ++index) {
                    const coordinate = index * grid.spacing - offset + 0.5
                    if (coordinate > limit + 1)
                        break
                    if ((grid.majorEvery > 0 && index % grid.majorEvery === 0) !== major)
                        continue
                    context.moveTo(horizontal ? 0 : coordinate, horizontal ? coordinate : 0)
                    context.lineTo(horizontal ? length : coordinate, horizontal ? coordinate : length)
                }
            }

            function strokeLines(context, strength: real, major: bool): void {
                if (strength <= 0)
                    return
                context.beginPath()
                appendLines(context, false, major)
                appendLines(context, true, major)
                context.strokeStyle = Qt.alpha(grid.tint, grid.tint.a * strength)
                context.lineWidth = major ? 1 : 0.7
                context.stroke()
            }

            onPaint: {
                const context = getContext("2d")
                context.reset()
                if (grid.chamfer > 0) {
                    const cut = grid.chamfer + 1
                    context.beginPath()
                    context.moveTo(cut, 1)
                    context.lineTo(width - 1, 1)
                    context.lineTo(width - 1, height - cut)
                    context.lineTo(width - cut, height - 1)
                    context.lineTo(1, height - 1)
                    context.lineTo(1, cut)
                    context.closePath()
                    context.clip()
                }
                strokeLines(context, grid.minorOpacity, false)
                if (grid.majorEvery > 0)
                    strokeLines(context, grid.majorOpacity, true)
            }
        }
    }
}
