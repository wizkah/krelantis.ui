pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Item {
    id: sceneEffects

    required property Theme theme
    property Item emissionSource: null

    readonly property EffectSettings settings: theme.effects
    readonly property real ambientStrength: Tokens.bounded(settings?.ambientIntensity, 0, 0.6)
    readonly property real bloomStrength: Tokens.bounded(settings?.bloomIntensity, 0, 1.5)
    readonly property bool effectsAvailable: visible && enabled && width > 2 && height > 2
        && Window.window?.visible === true && Window.visibility !== Window.Minimized
        && GraphicsInfo.shaderType === GraphicsInfo.RhiShader
        && (settings?.profile === EffectSettings.Balanced || settings?.profile === EffectSettings.Cinematic)

    function canSampleEmission(): bool {
        if (!emissionSource || !emissionSource.visible || emissionSource.Window.window !== Window.window
                || emissionSource.width <= 0 || emissionSource.height <= 0)
            return false
        for (let ancestor = sceneEffects as Item; ancestor; ancestor = ancestor.parent) {
            if (ancestor === emissionSource)
                return false
        }
        return true
    }

    Loader {
        anchors.fill: parent
        active: sceneEffects.effectsAvailable && sceneEffects.settings.ambientEnabled
            && sceneEffects.ambientStrength > 0

        sourceComponent: ShaderEffect {
            id: ambient

            readonly property color tint: sceneEffects.theme.accent
            readonly property real intensity: sceneEffects.ambientStrength
            readonly property point drift: Qt.point(Math.sin(phase) * 0.07, Math.cos(phase) * 0.05)
            readonly property point parallax: {
                const offset = Tokens.parallaxOffset(sceneEffects.settings)
                return Qt.point(offset.x / Math.max(1, width), offset.y / Math.max(1, height))
            }
            property real phase: 0
            fragmentShader: "shaders/ambient.frag.qsb"

            FrameAnimation {
                running: sceneEffects.settings.ambientDynamic && !sceneEffects.settings.reducedMotion
                onRunningChanged: {
                    if (!running)
                        ambient.phase = 0
                }
                onTriggered: ambient.phase = (ambient.phase + Math.min(frameTime, 0.05) * 0.2) % (2 * Math.PI)
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: sceneEffects.effectsAvailable && sceneEffects.settings.bloomEnabled
            && sceneEffects.bloomStrength > 0 && sceneEffects.canSampleEmission()

        sourceComponent: SceneBloom {
            emission: sceneEffects.emissionSource
            intensity: sceneEffects.bloomStrength
            radius: Tokens.bounded(sceneEffects.settings.bloomRadius, 2, 24, 8)
            resolution: Tokens.bounded(sceneEffects.settings.bloomResolution, 0.125, 1, 0.25)
        }
    }
}
