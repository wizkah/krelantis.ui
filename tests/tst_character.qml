import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "ColourCharacter"
    when: windowShown
    visible: true
    width: 300
    height: 190

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Item {
        id: scene
        anchors.fill: parent

        Rectangle {
            id: backdrop
            anchors.fill: parent
            color: theme.background

            Rectangle { x: 25; width: 12; height: parent.height; color: "#f0ee80" }
            Rectangle { y: 29; height: 12; width: parent.width; color: "#94cdff" }
        }

        Ui.UiPanel {
            id: panel
            x: 20
            y: 24
            width: 250
            height: 140
            theme: theme
            backdropSource: backdrop
        }
    }

    function init() {
        settings.characterOverrides = ({})
        settings.characterParameters = ({})
        settings.characterStrength = 1
        settings.profile = Ui.EffectSettings.Balanced
        settings.reducedMotion = false
        settings.scanlinesEnabled = false
        settings.rollingBandEnabled = false
        settings.bloomEnabled = false
        settings.scanSweepEnabled = false
        settings.parallaxEnabled = false
        settings.parallaxInput = Qt.point(0, 0)
        settings.violetParallaxStrength = 3
        theme.family = "blue"
    }

    function cleanup() {
        settings.profile = Ui.EffectSettings.Off
    }

    function enable(effect) {
        settings.setCharacterEffectEnabled(theme.family, effect, true)
    }

    function signalLayer() {
        return panel.background.children[0].item?.children[0]
    }

    function hasShaders() {
        return panel.GraphicsInfo.shaderType === GraphicsInfo.RhiShader
    }

    function changedPixels(before, after, xMin, xMax, yMin, yMax) {
        let changed = 0
        for (let y = yMin; y < yMax; ++y) {
            for (let x = xMin; x < xMax; ++x) {
                if (before.pixel(x, y) !== after.pixel(x, y))
                    ++changed
            }
        }
        return changed
    }

    function test_family_settings_are_independent() {
        verify(settings.characterEffectEnabled("blue", "streak"))
        verify(settings.characterEffectEnabled("violet", "streak"))
        settings.setCharacterEffectEnabled("blue", "streak", false)
        verify(!settings.characterEffectEnabled("blue", "streak"))
        verify(settings.characterEffectEnabled("violet", "streak"))
        settings.setCharacterEffectEnabled("blue", "grain", true)
        settings.setCharacterEffectEnabled("unknown", "streak", true)
        verify(!settings.characterEffectEnabled("blue", "grain"))
        verify(!settings.characterEffectEnabled("unknown", "streak"))
        verify(!settings.supportsCharacterEffect("neutral", "contrastPulse"))
        settings.setCharacterEffectEnabled("blue", "edgeRefraction", true)
        compare(settings.characterAmount("blue", "edgeRefraction"), 2.5)
        settings.setCharacterParameter("violet", "streakLength", 31)
        compare(settings.characterParameter("violet", "streakLength"), 31)
        compare(settings.characterParameter("blue", "streakLength"), 90)
        settings.setCharacterParameter("violet", "depthSpacing", 1)
        compare(settings.characterParameter("violet", "depthSpacing"), 4)
        settings.setCharacterParameter("blue", "depthSpacing", 8)
        compare(settings.characterParameter("blue", "depthSpacing"), 0)
        verify(!settings.supportsCharacterEffect("violet", "depthSpacing"))
        settings.characterStrength = 0.4
        fuzzyCompare(settings.characterAmount("blue", "edgeRefraction"), 1, 0.0001)
        settings.characterStrength = 0
        compare(settings.characterAmount("violet", "streak"), 0)
        verify(settings.characterEffectEnabled("violet", "streak"))
        settings.characterStrength = 1
        settings.profile = Ui.EffectSettings.Off
        compare(settings.characterAmount("blue", "edgeRefraction"), 0)
        verify(settings.characterEffectEnabled("blue", "edgeRefraction"))
    }

    function test_edge_refraction_and_violet_material() {
        const glass = panel.background.children[1]
        const base = grabImage(scene)
        enable("edgeRefraction")
        if (!hasShaders()) {
            compare(glass.item, null)
            compare(changedPixels(base, grabImage(scene), 25, 50, 35, 115), 0)
            return
        }

        tryVerify(() => glass.item !== null)
        compare(glass.item.edgeRefraction, 2.5)
        tryVerify(() => changedPixels(base, grabImage(scene), 25, 50, 35, 115) > 20)
        compare(changedPixels(base, grabImage(scene), 100, 145, 75, 120), 0)
        theme.family = "violet"
        tryCompare(glass, "item", null)
        const violetBase = grabImage(scene)
        enable("depth")
        tryVerify(() => changedPixels(violetBase, grabImage(scene), 90, 150, 100, 147) > 20)
        const violetDepth = grabImage(scene)
        compare(panel.background.depthSpacing, 8)
        settings.setCharacterParameter("violet", "depthSpacing", 5)
        compare(panel.background.depthSpacing, 5)
        tryVerify(() => changedPixels(violetDepth, grabImage(scene), 90, 150, 100, 147) > 20)
        const fineGrid = grabImage(scene)
        enable("material")
        tryVerify(() => glass.item !== null && glass.item.materialFinish === 1)
        tryVerify(() => changedPixels(fineGrid, grabImage(scene), 70, 220, 30, 42) > 20)
        panel.visible = false
        tryCompare(glass, "item", null)
        panel.visible = true
    }

    function test_green_pulse_and_lock() {
        theme.family = "green"
        enable("pulse")
        enable("lock")
        if (!hasShaders()) {
            compare(signalLayer(), undefined)
            return
        }
        const signal = signalLayer()
        tryVerify(() => signal.pulsePhase > 0 && signal.characterSurface.y > 0)
        settings.reducedMotion = true
        compare(signal.characterSurface.y, 0)
        panel.triggerSignalEffect()
        tryVerify(() => signal.characterSurface.z > 0)
        tryVerify(() => signal.characterSurface.z === 0)
    }

    function test_violet_depth_parallax_moves_the_content_relative_to_the_frame() {
        theme.family = "violet"
        enable("depth")
        const rest = panel.contentItem.mapToItem(scene, 0, 0)
        const framePosition = panel.mapToItem(scene, 0, 0)
        settings.parallaxEnabled = true
        settings.parallaxInput = Qt.point(1, -1)
        const expected = hasShaders() ? Qt.point(rest.x - 2, rest.y + 2) : rest
        compare(panel.contentItem.mapToItem(scene, 0, 0), expected)
        compare(panel.mapToItem(scene, 0, 0), framePosition)
        settings.violetParallaxStrength = 0
        compare(panel.contentItem.mapToItem(scene, 0, 0), rest)
        settings.violetParallaxStrength = 12
        if (hasShaders())
            compare(panel.contentItem.mapToItem(scene, 0, 0), Qt.point(rest.x - 10, rest.y + 10))
        settings.reducedMotion = true
        compare(panel.contentItem.mapToItem(scene, 0, 0), rest)
    }

    function test_amber_measure_and_red_contrast() {
        theme.family = "amber"
        enable("grain")
        enable("measure")
        enable("focusSweep")
        if (!hasShaders()) {
            compare(signalLayer(), undefined)
            return
        }

        const signal = signalLayer()
        fuzzyCompare(signal.characterSurface.x, 0.07, 0.0001)
        panel.triggerSignalEffect()
        tryVerify(() => signal.sweepPosition >= 0)
        compare(signal.characterEvent.x, 1)
        fuzzyCompare(signal.characterEvent.y, 0.4, 0.0001)
        settings.reducedMotion = true
        compare(signal.sweepPosition, -1)
        fuzzyCompare(signal.characterSurface.x, 0.07, 0.0001)
        settings.reducedMotion = false
        theme.family = "red"
        enable("contrastPulse")
        panel.triggerSignalEffect()
        tryVerify(() => signal.characterEvent.z > 0)
        verify(signal.visible)
        tryVerify(() => signal.characterEvent.z === 0)
    }
}
