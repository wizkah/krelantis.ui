pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Item {
    id: material

    required property Theme theme
    required property real chamfer
    readonly property EffectSettings settings: theme.effects
    readonly property real bandSpeed: Tokens.bounded(settings?.bandSpeed, 0, 2)
    readonly property bool cinematic: settings?.profile === EffectSettings.Cinematic
    readonly property real glowIntensity: Tokens.bounded(settings?.glowIntensity, 0, 1)
    readonly property vector3d geometry: Qt.vector3d(width, height, chamfer)
    readonly property bool motionAllowed: settings !== null && !settings.reducedMotion
    readonly property bool bandActive: motionAllowed && settings.rollingBandEnabled && bandSpeed > 0
    readonly property bool independent: settings?.interferenceMode === EffectSettings.InterferenceIndependent
    readonly property bool eventEnabled: independent ? settings.eventEffectsEnabled
        : settings?.interferenceMode === EffectSettings.InterferenceEvent
    readonly property bool continuousEnabled: independent ? settings.continuousEffectsEnabled
        : settings?.interferenceMode === EffectSettings.InterferenceContinuous
    readonly property real noise: continuousEnabled
        ? (settings.continuousNoiseEnabled ? Tokens.bounded(settings.continuousNoiseAmount, 0, 0.2) : 0)
        : (!independent && settings?.noiseEnabled ? Tokens.bounded(settings.noiseAmount, 0, 0.2) : 0)
    readonly property bool animatedNoise: continuousEnabled && motionAllowed && noise > 0
    readonly property real eventNoise: independent && motionAllowed && eventEnabled && settings.noiseEnabled
        ? Tokens.bounded(settings.noiseAmount, 0, 0.2) : 0
    readonly property real sweepStrength: motionAllowed && settings.scanSweepEnabled && (!independent || eventEnabled)
        ? Tokens.bounded(settings.scanSweepIntensity, 0, 1) : 0
    readonly property real continuousSweep: independent && motionAllowed && continuousEnabled && settings.continuousScanSweepEnabled
        ? Tokens.bounded(settings.continuousScanSweepIntensity, 0, 1) : 0
    readonly property real eventInterference: motionAllowed && eventEnabled && settings.interferenceEnabled
        ? Tokens.bounded(settings.interferenceAmount, 0, 1) : 0
    readonly property real continuousInterference: motionAllowed && continuousEnabled && settings.continuousInterferenceEnabled
        ? Tokens.bounded(settings.continuousInterferenceAmount, 0, 1) : 0
    property bool eventTriggered: false
    readonly property bool hasEventEffects: sweepStrength > 0 || eventInterference > 0 || eventNoise > 0
    readonly property bool continuousMotion: continuousInterference > 0 || animatedNoise || continuousSweep > 0
    readonly property real pulse: motionAllowed ? settings.characterAmount(theme.family, "pulse") : 0
    readonly property real lockEffect: settings?.characterAmount(theme.family, "lock") ?? 0
    readonly property real grain: settings?.characterAmount(theme.family, "grain") ?? 0
    readonly property real measure: motionAllowed ? settings.characterAmount(theme.family, "measure") : 0
    readonly property real focusSweep: motionAllowed ? settings.characterAmount(theme.family, "focusSweep") : 0
    readonly property real contrastPulse: motionAllowed ? settings.characterAmount(theme.family, "contrastPulse") : 0
    readonly property bool hasCharacterSweep: measure > 0 || focusSweep > 0
    readonly property real pulseRate: settings?.characterParameter(theme.family, "pulseRate") ?? 0
    readonly property int eventDuration: {
        if (lockEffect > 0)
            return settings.characterParameter(theme.family, "lockDuration")
        if (contrastPulse > 0)
            return settings.characterParameter(theme.family, "contrastDuration")
        if (measure > 0 || focusSweep > 0)
            return settings.characterParameter(theme.family, "measureDuration")
        return 720
    }

    function triggerSignalEffect(): void {
        if (hasEventEffects || hasCharacterSweep || lockEffect > 0 || contrastPulse > 0) {
            eventAnimation.stop()
            eventTriggered = hasEventEffects
            eventAnimation.duration = eventDuration
            eventAnimation.restart()
        }
    }

    onHasEventEffectsChanged: {
        if (!hasEventEffects)
            eventTriggered = false
    }

    onMotionAllowedChanged: {
        if (!motionAllowed && lockEffect <= 0)
            eventAnimation.stop()
    }

    NumberAnimation {
        id: eventAnimation
        target: signal
        property: "eventProgress"
        from: 0
        to: 1
        duration: 720
    }

    ShaderEffect {
        id: signal
        anchors.fill: parent
        visible: scanlineStrength > 0 || bandStrength > 0 || noiseStrength > 0 || eventNoiseStrength > 0
            || interferenceStrength > 0 || sweepPosition >= 0 || continuousSweepStrength > 0 || characterSurface.x > 0
            || characterSurface.y > 0 || characterSurface.z > 0 || characterEvent.z > 0
        readonly property vector3d frameGeometry: material.geometry
        readonly property real scanlineStrength: material.settings?.scanlinesEnabled
            ? Tokens.bounded(material.settings.scanlineStrength, 0, 1) : 0
        readonly property real scanlineSpacing: Tokens.bounded(material.settings?.scanlineSpacing, 3, 12, 4)
        readonly property real bandStrength: material.bandActive ? (material.cinematic ? 0.05 : 0.035) : 0
        readonly property real noiseStrength: material.noise
        readonly property real eventAmount: eventAnimation.running && material.eventTriggered ? 1 - eventProgress : 0
        readonly property real eventNoiseStrength: material.eventNoise * eventAmount
        readonly property point interferenceAmounts: Qt.point(material.continuousInterference, material.eventInterference * eventAmount)
        readonly property real interferenceStrength: interferenceAmounts.x + interferenceAmounts.y
        readonly property real noisePhase: material.animatedNoise ? Math.floor(interferenceTime * 24) : 0
        readonly property real sweepPosition: eventAnimation.running
            && (sweepStrength > 0 || material.hasCharacterSweep) ? eventProgress : -1
        readonly property real sweepStrength: material.eventTriggered ? material.sweepStrength : 0
        readonly property real continuousSweepStrength: material.continuousSweep
        readonly property real continuousSweepPosition: (interferenceTime % 3) / 1.5
        readonly property real eventFade: eventAnimation.running ? (1 - eventProgress) ** 2 : 0
        readonly property vector3d characterSurface: Qt.vector3d(material.grain,
            material.pulse * (0.5 + 0.5 * Math.sin(pulsePhase)), material.lockEffect * eventFade)
        readonly property vector3d characterEvent: Qt.vector3d(material.measure, material.focusSweep,
                                                               material.contrastPulse * eventFade)
        readonly property real grainSize: material.settings?.characterParameter(material.theme.family, "grainSize") || 1.5
        readonly property color tint: material.theme.accent
        property real phase: 0
        property real eventProgress: 0
        property real interferenceTime: 0
        property real pulsePhase: 0
        fragmentShader: "shaders/panel-signal.frag.qsb"

        FrameAnimation {
            id: clock
            running: material.bandActive || material.continuousMotion || material.pulse > 0
            onTriggered: {
                const delta = Math.min(frameTime, 0.05)
                if (material.bandActive)
                    signal.phase = (signal.phase + delta * material.bandSpeed) % 1
                if (material.continuousMotion)
                    signal.interferenceTime = (signal.interferenceTime + delta) % 60
                if (material.pulse > 0)
                    signal.pulsePhase = (signal.pulsePhase + delta * 2 * Math.PI * material.pulseRate) % (2 * Math.PI)
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: material.cinematic && material.settings?.glowEnabled === true && material.glowIntensity > 0
        sourceComponent: ShaderEffect {
            readonly property vector3d frameGeometry: material.geometry
            readonly property color tint: material.theme.accent
            readonly property int resolution: Tokens.bounded(material.settings?.glowResolution, 64, 512, 128)
            opacity: material.glowIntensity
            layer.enabled: true
            layer.smooth: true
            layer.textureSize: Qt.size(resolution, resolution)
            fragmentShader: "shaders/panel-glow.frag.qsb"
        }
    }
}
