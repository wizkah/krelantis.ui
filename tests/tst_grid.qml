import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Grid"
    when: windowShown
    visible: true
    width: 280
    height: 190

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.background

        Ui.UiGrid { id: backdrop; anchors.fill: parent; theme: theme }

        Item {
            id: positioner
            x: 13
            y: 11

            Ui.UiPanel {
                id: panel
                x: 18
                y: 20
                width: 180
                height: 130
                theme: theme
            }
        }
    }

    function init() {
        settings.gridMode = Ui.EffectSettings.GridOff
        settings.profile = Ui.EffectSettings.Off
        settings.reducedMotion = false
        settings.scanlinesEnabled = false
        settings.rollingBandEnabled = false
        settings.resetGrid()
        positioner.x = 13
        backdrop.visible = true
    }

    function test_live_grid_and_alignment_data() {
        return [
            { tag: "static", mode: Ui.EffectSettings.GridStatic },
            { tag: "gpu_or_fallback", mode: Ui.EffectSettings.GridGpu }
        ]
    }

    function test_live_grid_and_alignment(data) {
        const plain = grabImage(scene)
        settings.profile = Ui.EffectSettings.Balanced
        settings.gridMode = data.mode

        tryVerify(() => grabImage(scene).pixel(20, 13) !== plain.pixel(20, 13))
        tryVerify(() => grabImage(scene).pixel(40, 53) !== plain.pixel(40, 53))
        compare(grabImage(scene).pixel(51, 53), plain.pixel(51, 53))
        const chamfered = grabImage(scene)
        compare(chamfered.pixel(40, 31), chamfered.pixel(40, 30))
        const globalLine = grabImage(scene).pixel(40, 53)

        settings.gridAlignment = Ui.EffectSettings.GridLocal
        tryVerify(() => grabImage(scene).pixel(40, 53) !== globalLine)
        verify(grabImage(scene).pixel(40, 53) !== plain.pixel(40, 53))
        settings.gridAlignment = Ui.EffectSettings.GridAnchored
        tryVerify(() => grabImage(scene).pixel(51, 53) !== plain.pixel(51, 53))
        compare(grabImage(scene).pixel(40, 53), plain.pixel(40, 53))

        positioner.x += 3
        tryVerify(() => grabImage(scene).pixel(54, 53) !== plain.pixel(54, 53))
        compare(grabImage(scene).pixel(51, 53), plain.pixel(51, 53))

        settings.resetGrid()
        tryVerify(() => grabImage(scene).pixel(40, 53) !== plain.pixel(40, 53))
        settings.gridSpacing = 23
        tryVerify(() => grabImage(scene).pixel(46, 53) !== plain.pixel(46, 53))
        compare(grabImage(scene).pixel(40, 53), plain.pixel(40, 53))
        settings.gridMinorOpacity = 0
        tryVerify(() => grabImage(scene).pixel(46, 53) === plain.pixel(46, 53))
        verify(grabImage(scene).pixel(92, 53) !== plain.pixel(92, 53))
        settings.gridMajorOpacity = 0
        tryVerify(() => grabImage(scene).pixel(92, 53) === plain.pixel(92, 53))
        settings.gridMajorOpacity = 0.6
        tryVerify(() => grabImage(scene).pixel(92, 53) !== plain.pixel(92, 53))
        settings.gridMajorEvery = 0
        tryVerify(() => grabImage(scene).pixel(92, 53) === plain.pixel(92, 53))
        settings.resetGrid()
        compare(settings.gridMode, data.mode)
        compare(settings.gridSpacing, 20)
        compare(settings.gridMinorOpacity, 0.16)
        compare(settings.gridMajorOpacity, 0.22)
        compare(settings.gridMajorEvery, 4)
    }

    function test_policy_and_resource_lifetime() {
        const renderer = backdrop.children[0]
        const plain = grabImage(scene).pixel(20, 13)
        compare(renderer.item, null)
        settings.gridMode = Ui.EffectSettings.GridGpu
        tryVerify(() => renderer.item !== null)
        verify(!renderer.useShader)
        tryVerify(() => grabImage(scene).pixel(20, 13) !== plain)

        settings.profile = Ui.EffectSettings.Balanced
        compare(renderer.useShader, backdrop.GraphicsInfo.shaderType === GraphicsInfo.RhiShader)
        const activeLayer = renderer.item
        settings.reducedMotion = true
        compare(renderer.item, activeLayer)
        backdrop.visible = false
        tryCompare(renderer, "item", null)
        tryVerify(() => grabImage(scene).pixel(20, 13) === plain)
        backdrop.visible = true
        tryVerify(() => renderer.item !== null)
        settings.gridMode = Ui.EffectSettings.GridOff
        tryCompare(renderer, "item", null)
        tryVerify(() => grabImage(scene).pixel(20, 13) === plain)
    }
}
