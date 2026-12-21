pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Loader {
    id: coating

    required property Theme theme
    required property real cornerCut
    required property bool effectsAvailable

    readonly property EffectSettings settings: theme.effects
    readonly property real share: settings?.activePanelCrtStrength ?? 0
    readonly property real scan: amount("scan")
    readonly property real roll: amount("roll")
    readonly property real beam: amount("beam")
    readonly property real mask: amount("mask")
    readonly property real hsync: amount("hsync")
    readonly property real idle: amount("idle")
    readonly property real flicker: amount("flicker")
    readonly property real grain: amount("grain")
    readonly property bool animated: roll > 0 || beam > 0 || hsync > 0 || idle > 0 || flicker > 0

    active: effectsAvailable && share > 0 && (scan > 0 || mask > 0 || grain > 0 || animated)

    function amount(effect: string): real {
        return settings?.scaledCrtAmount(theme.family, effect, share) ?? 0
    }

    sourceComponent: ShaderEffect {
        readonly property size itemSize: Qt.size(width, height)
        readonly property real sceneY: Tokens.scenePosition(coating).y
        readonly property real sceneH: Math.max(1, coating.Window.window?.height ?? height)
        readonly property real time: phase.time
        readonly property real chamfer: coating.cornerCut
        readonly property real scan: coating.scan
        readonly property real scanPitch: Tokens.crtValue(coating.theme.family, "pitch")
        readonly property real roll: coating.roll
        readonly property real rollSpeed: Tokens.crtValue(coating.theme.family, "rollSpeed")
        readonly property real rollWidth: Tokens.crtValue(coating.theme.family, "rollWidth")
        readonly property real hsync: coating.hsync
        readonly property real hsyncRate: Tokens.crtValue(coating.theme.family, "hsyncRate")
        readonly property real idle: coating.idle
        readonly property real flicker: coating.flicker
        readonly property real beam: coating.beam
        readonly property real beamPeriod: Tokens.crtValue(coating.theme.family, "beamPeriod")
        readonly property real mask: coating.mask
        readonly property real grain: coating.grain
        readonly property real grainSize: Tokens.crtValue(coating.theme.family, "grainSize") || 1.5
        readonly property color tint: coating.theme.accent

        vertexShader: "shaders/effect.vert.qsb"
        fragmentShader: "shaders/panel-crt.frag.qsb"

        CrtPhase {
            id: phase
            running: coating.animated
        }
    }
}
