import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Lighting"
    when: windowShown
    visible: true
    width: 300
    height: 230

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Item {
        id: scene
        anchors.fill: parent

        Rectangle {
            id: background
            anchors.fill: parent
            color: theme.background

            Rectangle {
                x: 143
                y: 120
                width: 22
                height: 104
                color: "#ffff40"
            }
        }

        Ui.UiSceneEffects {
            id: lighting
            anchors.fill: parent
            theme: theme
            emissionSource: emitter
        }

        Item {
            id: emitter
            anchors.fill: parent

            Rectangle { x: 28; y: 30; width: 12; height: 12; color: "#f0b040" }
        }

        Ui.UiPanel {
            id: panel
            x: 80
            y: 120
            width: 170
            height: 90
            theme: theme
            backdropSource: background
        }
    }

    function init() {
        settings.profile = Ui.EffectSettings.Off
        settings.reducedMotion = false
        settings.ambientEnabled = false
        settings.ambientDynamic = false
        settings.bloomEnabled = false
        settings.bloomIntensity = 1.5
        settings.bloomRadius = 12
        settings.bloomResolution = 0.25
        settings.transparencyEnabled = false
        settings.glassBlur = 6
        settings.dispersionEnabled = false
        settings.parallaxEnabled = false
        settings.parallaxInput = Qt.point(0, 0)
        settings.refractionEnabled = false
        settings.scanlinesEnabled = false
        settings.rollingBandEnabled = false
        settings.noiseEnabled = false
        settings.scanSweepEnabled = false
        settings.interferenceMode = Ui.EffectSettings.InterferenceOff
        settings.eventEffectsEnabled = false
        settings.continuousEffectsEnabled = false
        settings.interferenceEnabled = true
        settings.continuousInterferenceEnabled = true
        settings.continuousNoiseEnabled = false
        settings.continuousScanSweepEnabled = false
        lighting.visible = true
        lighting.emissionSource = emitter
    }

    function pixel(x, y) {
        return grabImage(scene).pixel(x, y)
    }

    function test_scene_light_and_emission() {
        const ambient = lighting.children[0]
        const bloom = lighting.children[1]
        const plain = pixel(120, 45)
        const unlit = pixel(44, 35)
        settings.ambientEnabled = true
        settings.ambientDynamic = true
        settings.bloomEnabled = true
        compare(ambient.item, null)
        compare(bloom.item, null)
        settings.profile = Ui.EffectSettings.Balanced

        if (lighting.GraphicsInfo.shaderType !== GraphicsInfo.RhiShader) {
            compare(ambient.item, null)
            compare(bloom.item, null)
            compare(pixel(120, 45), plain)
            compare(pixel(44, 35), unlit)
            return
        }

        tryVerify(() => ambient.item !== null && bloom.item !== null)
        tryVerify(() => pixel(120, 45) !== plain)
        tryVerify(() => ambient.item.phase > 0)
        settings.reducedMotion = true
        tryCompare(ambient.item, "phase", 0)
        const staticFrame = pixel(120, 45)
        wait(80)
        compare(pixel(120, 45), staticFrame)

        settings.parallaxEnabled = true
        settings.parallaxInput = Qt.point(1, -1)
        compare(ambient.item.parallax, Qt.point(0, 0))
        settings.reducedMotion = false
        verify(ambient.item.parallax.x > 0 && ambient.item.parallax.y < 0)
        settings.ambientEnabled = false
        tryCompare(ambient, "item", null)
        tryVerify(() => pixel(44, 35) !== unlit)
        tryVerify(() => pixel(45, 37) !== unlit)
        compare(pixel(120, 45), plain)

        const renderer = bloom.item
        compare(renderer.targetSize, Qt.size(75, 58))
        settings.bloomRadius = 22
        compare(bloom.item, renderer)
        compare(renderer.radius, 22)
        settings.bloomResolution = 0.5
        compare(renderer.targetSize, Qt.size(150, 115))
        settings.bloomIntensity = 0
        tryCompare(bloom, "item", null)
        tryVerify(() => pixel(44, 35) === unlit)
        settings.bloomIntensity = 1
        tryVerify(() => bloom.item !== null)
        lighting.emissionSource = scene
        tryCompare(bloom, "item", null)
        lighting.emissionSource = emitter
        tryVerify(() => bloom.item !== null)
        lighting.visible = false
        tryCompare(bloom, "item", null)
    }

    function test_glass_and_static_path() {
        const glass = panel.background.children[1]
        const solid = pixel(150, 150)
        settings.profile = Ui.EffectSettings.Balanced
        settings.transparencyEnabled = true
        tryVerify(() => pixel(150, 150) !== solid)

        if (panel.GraphicsInfo.shaderType === GraphicsInfo.RhiShader) {
            tryVerify(() => glass.item !== null)
            const renderer = glass.item
            const nearEdge = pixel(133, 150)
            settings.glassBlur = 12
            tryVerify(() => pixel(133, 150) !== nearEdge)
            compare(glass.item, renderer)
            settings.glassBlur = 1
            verify(waitForRendering(scene))
            const withoutDispersion = pixel(141, 150)
            settings.dispersionAmount = 3
            settings.dispersionEnabled = true
            tryVerify(() => pixel(141, 150) !== withoutDispersion)
            settings.parallaxEnabled = true
            settings.parallaxInput = Qt.point(1, 0)
            compare(renderer.parallax, Qt.point(4, 0))
            settings.reducedMotion = true
            compare(renderer.parallax, Qt.point(0, 0))
            compare(glass.item, renderer)
        } else {
            compare(glass.item, null)
        }

        settings.profile = Ui.EffectSettings.Off
        tryCompare(glass, "item", null)
        tryVerify(() => pixel(150, 150) === solid)
    }

    function test_noise_event_and_continuous_interference() {
        const material = panel.background.children[0]
        settings.profile = Ui.EffectSettings.Balanced
        settings.interferenceMode = Ui.EffectSettings.InterferenceEvent
        settings.scanSweepEnabled = true

        if (panel.GraphicsInfo.shaderType !== GraphicsInfo.RhiShader) {
            compare(material.item, null)
            panel.triggerSignalEffect()
            return
        }

        tryVerify(() => material.item !== null)
        const signal = material.item.children[0]
        compare(signal.sweepPosition, -1)
        compare(signal.interferenceStrength, 0)
        panel.triggerSignalEffect()
        tryVerify(() => signal.sweepPosition >= 0 && signal.interferenceStrength > 0)
        tryCompare(signal, "sweepPosition", -1)
        compare(signal.interferenceStrength, 0)

        settings.interferenceMode = Ui.EffectSettings.InterferenceContinuous
        tryVerify(() => signal.interferenceTime > 0)
        settings.continuousInterferenceEnabled = false
        settings.continuousNoiseEnabled = true
        settings.continuousNoiseAmount = 0.035
        compare(signal.interferenceStrength, 0)
        compare(signal.noiseStrength, 0.035)
        tryVerify(() => signal.noisePhase > 0)
        settings.interferenceMode = Ui.EffectSettings.InterferenceEvent
        compare(signal.noiseStrength, 0)
        settings.interferenceEnabled = false
        panel.triggerSignalEffect()
        compare(signal.interferenceStrength, 0)
        settings.interferenceMode = Ui.EffectSettings.InterferenceContinuous
        settings.reducedMotion = true
        compare(signal.interferenceStrength, 0)
        panel.triggerSignalEffect()
        compare(signal.sweepPosition, -1)
        const time = signal.interferenceTime
        wait(80)
        compare(signal.interferenceTime, time)
        compare(signal.noiseStrength, 0.035)
        compare(signal.noisePhase, 0)
        settings.profile = Ui.EffectSettings.Off
        tryCompare(material, "item", null)
    }

    function test_independent_signal_effects_can_run_together() {
        settings.profile = Ui.EffectSettings.Cinematic
        settings.interferenceMode = Ui.EffectSettings.InterferenceIndependent
        settings.eventEffectsEnabled = true
        settings.continuousEffectsEnabled = true
        settings.noiseEnabled = true
        settings.scanSweepEnabled = true
        settings.continuousInterferenceEnabled = false
        settings.continuousNoiseEnabled = true
        settings.continuousNoiseAmount = 0.035
        settings.continuousScanSweepEnabled = true
        settings.continuousScanSweepIntensity = 0.3

        const material = panel.background.children[0]
        if (panel.GraphicsInfo.shaderType !== GraphicsInfo.RhiShader) {
            compare(material.item, null)
            return
        }

        tryVerify(() => material.item !== null)
        const signal = material.item.children[0]
        compare(signal.noiseStrength, 0.035)
        compare(signal.eventNoiseStrength, 0)
        compare(signal.interferenceStrength, 0)
        compare(signal.sweepPosition, -1)
        compare(signal.continuousSweepStrength, 0.3)
        tryVerify(() => signal.continuousSweepPosition > 0)

        panel.triggerSignalEffect()
        tryVerify(() => signal.eventNoiseStrength > 0 && signal.interferenceStrength > 0 && signal.sweepPosition >= 0)
        compare(signal.noiseStrength, 0.035)
        compare(signal.continuousSweepStrength, 0.3)
        settings.continuousEffectsEnabled = false
        compare(signal.noiseStrength, 0)
        compare(signal.continuousSweepStrength, 0)
        verify(signal.eventNoiseStrength > 0)
        settings.eventEffectsEnabled = false
        compare(signal.eventNoiseStrength, 0)
        compare(signal.interferenceStrength, 0)
        compare(signal.sweepPosition, -1)
        settings.continuousEffectsEnabled = true
        compare(signal.noiseStrength, 0.035)
        compare(signal.continuousSweepStrength, 0.3)
    }
}
