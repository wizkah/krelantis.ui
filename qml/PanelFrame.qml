pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "Tokens.js" as Tokens

Shape {
    id: frame

    required property Theme theme
    property Item backdropSource: null
    property point backdropOrigin: Qt.point(0, 0)
    property real depthHeaderHeight: 44
    readonly property alias crtOverlay: crt

    readonly property real rightEdge: Math.max(0.5, width - 0.5)
    readonly property real bottomEdge: Math.max(0.5, height - 0.5)
    readonly property real chamfer: Math.min(12, rightEdge - 0.5, bottomEdge - 0.5)
    readonly property color markerColor: enabled ? theme.accent : theme.disabledBorder
    readonly property EffectSettings settings: theme.effects
    readonly property bool effectsRequested: settings?.profile === EffectSettings.Balanced
        || settings?.profile === EffectSettings.Cinematic
    readonly property bool transparent: effectsRequested && settings.transparencyEnabled
    readonly property real refraction: settings?.profile === EffectSettings.Cinematic && settings.refractionEnabled
        ? Tokens.bounded(settings.refractionStrength, 0, 1) : 0
    readonly property real blurRadius: transparent ? Tokens.bounded(settings.glassBlur, 0, 12) : 0
    readonly property real dispersion: transparent && settings.dispersionEnabled
        ? Tokens.bounded(settings.dispersionAmount, 0, 3) : 0
    readonly property real edgeRefraction: settings?.characterAmount(theme.family, "edgeRefraction") ?? 0
    readonly property real materialFinish: settings?.characterAmount(theme.family, "material") ?? 0
    readonly property point parallax: effectsRequested ? Tokens.parallaxOffset(settings) : Qt.point(0, 0)
    readonly property real depth: settings?.characterAmount(theme.family, "depth") ?? 0
    readonly property real depthSpacing: settings?.characterParameter(theme.family, "depthSpacing") || 8
    readonly property point depthMotion: {
        const distance = effectsAvailable && settings?.parallaxEnabled && !settings.reducedMotion
            ? Tokens.bounded(settings.violetParallaxStrength, 0, Tokens.depthParallax.maximum) * depth : 0
        return Qt.point(-distance * Tokens.bounded(settings?.parallaxInput.x, -1, 1),
                        -distance * Tokens.bounded(settings?.parallaxInput.y, -1, 1))
    }
    readonly property point contentShift: Qt.point(Math.round(depthMotion.x * Tokens.depthParallax.near),
                                                   Math.round(depthMotion.y * Tokens.depthParallax.near))
    readonly property bool parallaxRequested: transparent && settings.parallaxEnabled && !settings.reducedMotion
        && Tokens.bounded(settings.parallaxStrength, 0, 12) > 0
    readonly property bool usesGlassCapture: effectsAvailable && canSampleBackdrop()
        && (refraction > 0 || blurRadius > 0 || dispersion > 0 || parallaxRequested
            || edgeRefraction > 0 || materialFinish > 0)
    readonly property bool effectsAvailable: enabled && visible && width > 2 && height > 2
        && Window.window?.visible === true && Window.visibility !== Window.Minimized
        && GraphicsInfo.shaderType === GraphicsInfo.RhiShader

    function canSampleBackdrop(): bool {
        if (!backdropSource || backdropSource.Window.window !== frame.Window.window
                || backdropSource.width <= 0 || backdropSource.height <= 0)
            return false
        for (let ancestor = frame; ancestor; ancestor = ancestor.parent) {
            if (ancestor === backdropSource)
                return false
        }
        return true
    }

    function triggerSignalEffect(): void {
        const activeMaterial = material.item as PanelMaterial
        activeMaterial?.triggerSignalEffect()
    }

    function originInBackdrop(): point {
        if (!backdropSource)
            return Qt.point(0, 0)
        const framePosition = Tokens.scenePosition(frame)
        const sourcePosition = Tokens.scenePosition(backdropSource)
        return Qt.point(framePosition.x - sourcePosition.x, framePosition.y - sourcePosition.y)
    }

    ShapePath {
        fillColor: {
            if (!frame.enabled)
                return frame.theme.disabledSurface
            const surface = frame.theme.panelSurface
            return frame.transparent && !frame.usesGlassCapture ? Qt.alpha(surface, surface.a * 0.82) : surface
        }
        strokeColor: frame.enabled ? frame.theme.panelBorder : frame.theme.disabledBorder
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

    ShapePath {
        fillColor: "transparent"
        strokeColor: frame.width >= 36 && frame.height >= 36 ? frame.markerColor : "transparent"
        strokeWidth: 1
        startX: frame.width - 18.5
        startY: 4.5
        PathLine { x: frame.width - 4.5; y: 4.5 }
        PathLine { x: frame.width - 4.5; y: 18.5 }
        PathMove { x: 4.5; y: frame.height - 18.5 }
        PathLine { x: 4.5; y: frame.height - 4.5 }
        PathLine { x: 18.5; y: frame.height - 4.5 }
    }

    Loader {
        id: material
        anchors.fill: parent
        active: frame.effectsRequested && frame.effectsAvailable
        sourceComponent: PanelMaterial {
            theme: frame.theme
            chamfer: frame.chamfer
        }
    }

    Loader {
        anchors.fill: parent
        active: frame.usesGlassCapture
        sourceComponent: BackdropRefraction {
            backdrop: frame.backdropSource
            captureOrigin: frame.backdropOrigin
            chamfer: frame.chamfer
            refractionStrength: frame.refraction
            edgeRefraction: frame.edgeRefraction
            materialFinish: frame.materialFinish
            tint: frame.theme.accent
            blurRadius: frame.blurRadius
            dispersion: frame.dispersion
            parallax: frame.transparent ? frame.parallax : Qt.point(0, 0)
            transmission: frame.transparent ? 0.18 : 0
        }
    }

    GridLayer {
        anchors.fill: parent
        settings: frame.theme.effects
        chamfer: frame.chamfer
        anchored: settings?.gridAlignment === EffectSettings.GridAnchored
        tint: settings?.gridAlignment === EffectSettings.GridLocal || anchored
            ? Qt.alpha(frame.theme.accent, frame.theme.accent.a * 0.5) : frame.theme.panelBorder
    }

    Loader {
        anchors.fill: parent
        active: frame.effectsAvailable && frame.depth > 0
        sourceComponent: ShaderEffect {
            readonly property size itemSize: Qt.size(width, height)
            readonly property point sceneOrigin: Tokens.scenePosition(frame)
            readonly property real header: frame.depthHeaderHeight
            readonly property real chamfer: frame.chamfer
            readonly property real depth: frame.depth
            readonly property real gridPitch: frame.depthSpacing
            readonly property point farShift: Qt.point(frame.depthMotion.x * Tokens.depthParallax.far,
                                                       frame.depthMotion.y * Tokens.depthParallax.far)
            readonly property point middleShift: Qt.point(Math.round(frame.depthMotion.x * Tokens.depthParallax.middle),
                                                          Math.round(frame.depthMotion.y * Tokens.depthParallax.middle))
            readonly property color gridTint: frame.theme.signalBars
            readonly property color plateTint: frame.theme.panelBorder
            readonly property color rimTint: frame.theme.accent
            fragmentShader: "shaders/panel-depth.frag.qsb"
        }
    }

    PanelCrt {
        id: crt
        parent: frame.parent
        anchors.fill: frame
        z: 3
        theme: frame.theme
        cornerCut: frame.chamfer
        effectsAvailable: frame.effectsAvailable
    }
}
