pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Item {
    id: surface

    required property Theme theme
    default property alias content: contentItems.data
    property bool crtSignalEnabled: true
    property bool redCharacterEnabled: true
    property color backgroundColor: "transparent"
    property var persistenceKey
    property Item persistenceSource: null
    // Scales the shared afterglow strength for content that needs less or more of it.
    property real persistenceScale: 1

    readonly property EffectSettings settings: theme.effects
    readonly property bool effectsAvailable: visible && enabled && width > 2 && height > 2
        && Window.window?.visible === true && Window.visibility !== Window.Minimized
        && GraphicsInfo.shaderType === GraphicsInfo.RhiShader
        && settings !== null
        && (settings.profile === EffectSettings.Balanced || settings.profile === EffectSettings.Cinematic)
    readonly property bool motionAllowed: effectsAvailable && !settings.reducedMotion
    readonly property bool crtAvailable: effectsAvailable && crtSignalEnabled
    readonly property bool redCharacterAvailable: motionAllowed && redCharacterEnabled
    readonly property real flicker: redCharacterAvailable ? settings.characterAmount(theme.family, "flicker") : 0
    readonly property real idleInterference: redCharacterAvailable ? settings.characterAmount(theme.family, "idleInterference") : 0
    readonly property real alertStrength: redCharacterAvailable ? settings.characterAmount(theme.family, "alertInterference") : 0
    readonly property real alertInterference: alertAnimation.running ? alertAnimation.envelope * alertStrength : 0
    readonly property real scan: crtAvailable ? settings.crtAmount(theme.family, "scan") : 0
    readonly property real roll: crtAvailable ? settings.crtAmount(theme.family, "roll") : 0
    readonly property real hsync: crtAvailable ? settings.crtAmount(theme.family, "hsync") : 0
    readonly property real persistenceAmount: crtAvailable
        ? Tokens.bounded(settings.persistenceStrength * persistenceScale, 0, 1.5) : 0
    // Fraction of the trail retained per 60 Hz frame; the amount stretches or shortens its lifetime.
    readonly property real persistence: persistenceAmount > 0
        ? Math.pow(settings.crtAmount(theme.family, "persistence"), 1 / persistenceAmount) : 0
    readonly property real raster: crtAvailable ? settings.crtAmount(theme.family, "raster") : 0
    readonly property real beam: crtAvailable ? settings.crtAmount(theme.family, "beam") : 0
    readonly property real mask: crtAvailable ? settings.crtAmount(theme.family, "mask") : 0
    readonly property real fringing: crtAvailable ? settings.crtAmount(theme.family, "fringing") : 0
    readonly property real grain: crtAvailable ? settings.crtAmount(theme.family, "grain") : 0
    readonly property real crtIdle: crtAvailable ? settings.crtAmount(theme.family, "idle") : 0
    readonly property real crtFlicker: crtAvailable ? settings.crtAmount(theme.family, "flicker") : 0

    implicitWidth: contentItems.childrenRect.width
    implicitHeight: contentItems.childrenRect.height

    function triggerAlert(): void {
        if (alertStrength <= 0)
            return
        burst.stop()
        burst.duration = settings.characterParameter(theme.family, "alertDuration")
        burst.start()
    }

    function triggerSyncLoss(): void {
        if (hsync > 0)
            syncAnimation.restart()
    }

    function triggerRasterBuild(): void {
        if (raster > 0)
            rasterAnimation.restart()
    }

    onAlertStrengthChanged: {
        if (alertStrength <= 0)
            burst.stop()
    }

    onHsyncChanged: {
        if (hsync <= 0)
            syncAnimation.stop()
    }
    onRasterChanged: {
        if (raster <= 0)
            rasterAnimation.stop()
    }
    onPersistenceKeyChanged: {
        if (persistence > 0)
            phosphorTimer.restart()
    }
    onPersistenceChanged: {
        if (persistence <= 0)
            phosphorTimer.stop()
    }

    readonly property NumberAnimation burst: NumberAnimation {
        id: alertAnimation
        property real envelope: 0
        target: alertAnimation
        property: "envelope"
        from: 1
        to: 0
    }

    readonly property NumberAnimation syncLoss: NumberAnimation {
        id: syncAnimation
        property real envelope: 0
        target: syncAnimation
        property: "envelope"
        from: 1
        to: 0
        duration: 180
    }

    readonly property NumberAnimation rasterBuild: NumberAnimation {
        id: rasterAnimation
        property real progress: 0
        target: rasterAnimation
        property: "progress"
        from: 0
        to: 1
        duration: 1139
    }

    readonly property Timer phosphorTimer: Timer { interval: 900 }

    readonly property Loader phosphorLayer: Loader {
        parent: signalContent
        x: surface.persistenceSource?.x ?? 0
        y: surface.persistenceSource?.y ?? 0
        width: surface.persistenceSource?.width ?? signalContent.width
        height: surface.persistenceSource?.height ?? signalContent.height
        z: -1
        active: surface.persistence > 0
        sourceComponent: PhosphorTrail {
            target: surface.persistenceSource ?? contentItems
            decay: surface.persistence
            intensity: Math.min(1, surface.persistenceAmount)
            updating: surface.phosphorTimer.running
        }
    }

    readonly property Item surfaceContent: Item {
        id: signalContent

        parent: surface
        anchors.fill: parent
        clip: layer.enabled
        layer.enabled: surface.flicker > 0 || surface.idleInterference > 0 || surface.alertInterference > 0
            || surface.hsync > 0 || surface.beam > 0 || surface.mask > 0 || surface.fringing > 0
            || surface.scan > 0 || surface.roll > 0 || surface.grain > 0
            || surface.crtIdle > 0 || surface.crtFlicker > 0 || rasterAnimation.running
        layer.smooth: true
        layer.effect: ShaderEffect {
            id: distortion

            property var source
            readonly property size itemSize: Qt.size(width, height)
            readonly property point windowSpan: Qt.point(Tokens.scenePosition(surface).y,
                                                          surface.Window.window?.height ?? height)
            readonly property real idle: Math.max(surface.idleInterference, surface.crtIdle)
            readonly property real alert: surface.alertInterference
            readonly property real flicker: Math.max(surface.flicker * (1 + Math.min(alert, 4) * 0.6), surface.crtFlicker)
            readonly property vector4d crt: Qt.vector4d(surface.hsync, surface.beam, surface.mask, surface.fringing)
            readonly property real hsyncRate: Tokens.crtValue(surface.theme.family, "hsyncRate")
            readonly property real syncBurst: syncAnimation.running ? syncAnimation.envelope : 0
            readonly property real beamPeriod: Tokens.crtValue(surface.theme.family, "beamPeriod")
            readonly property real rasterFront: rasterAnimation.running ? rasterAnimation.progress : -1
            readonly property real grain: surface.grain
            readonly property real grainSize: Tokens.crtValue(surface.theme.family, "grainSize") || 1.5
            readonly property color backing: surface.backgroundColor
            readonly property vector4d rasterLines: Qt.vector4d(surface.scan, Tokens.crtValue(surface.theme.family, "pitch") || 3,
                                                                surface.roll, Tokens.crtValue(surface.theme.family, "rollWidth"))
            readonly property real rollSpeed: Tokens.crtValue(surface.theme.family, "rollSpeed")
            readonly property color tint: surface.theme.accent
            readonly property real time: timebase.time
            fragmentShader: "shaders/signal-distortion.frag.qsb"

            CrtPhase {
                id: timebase

                running: signalContent.layer.enabled && (distortion.flicker > 0 || distortion.idle > 0
                         || surface.alertInterference > 0 || surface.roll > 0 || surface.hsync > 0 || surface.beam > 0)
            }
        }

        Rectangle {
            anchors.fill: parent
            visible: color.a > 0
            color: surface.backgroundColor
            z: -2
        }

        Item {
            id: contentItems
            anchors.fill: parent
        }
    }
}
