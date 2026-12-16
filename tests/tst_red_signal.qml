import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "RedSignal"
    when: windowShown
    visible: true
    width: 320
    height: 170

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; family: "red"; effects: settings }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.background

        Ui.UiSignalSurface {
            id: surface
            x: 20
            y: 20
            width: 270
            height: 114
            theme: theme

            Rectangle {
                anchors.fill: parent
                color: "#633047"

                Rectangle {
                    x: 35
                    width: 16
                    height: parent.height
                    color: "#ffc4d4"
                }

                Text {
                    x: 70
                    y: 30
                    text: "Receiver error"
                    font.pixelSize: 24
                    color: "white"
                }
            }
        }
    }

    function init() {
        theme.family = "red"
        settings.characterOverrides = ({})
        settings.characterParameters = ({})
        settings.profile = Ui.EffectSettings.Cinematic
        settings.reducedMotion = false
    }

    function cleanup() {
        settings.profile = Ui.EffectSettings.Off
    }

    function test_flicker_and_idle_interference_independent() {
        const supported = surface.GraphicsInfo.shaderType === GraphicsInfo.RhiShader
        settings.setCharacterEffectEnabled("red", "idleInterference", false)
        const layer = surface.surfaceContent.layer
        compare(layer.enabled, supported)
        compare(surface.flicker, supported ? 0.06 : 0)
        compare(surface.idleInterference, 0)
        const background = grabImage(scene).pixel(250, 60)
        if (supported)
            tryVerify(() => grabImage(scene).pixel(250, 60) !== background)
        else
            compare(grabImage(scene).pixel(250, 60), background)

        settings.setCharacterEffectEnabled("red", "flicker", false)
        tryCompare(layer, "enabled", false)
        const undistorted = grabImage(scene).pixel(55, 74)
        settings.setCharacterEffectEnabled("red", "idleInterference", true)
        compare(surface.idleInterference, supported ? 0.9 : 0)
        if (supported)
            tryVerify(() => grabImage(scene).pixel(55, 74) !== undistorted)
        else
            compare(grabImage(scene).pixel(55, 74), undistorted)
        theme.family = "blue"
        tryCompare(layer, "enabled", false)
        verify(!settings.supportsCharacterEffect("blue", "flicker"))
        verify(settings.characterEffectEnabled("red", "idleInterference"))
    }

    function test_error_burst_stops_and_respects_reduced_motion() {
        settings.setCharacterEffectEnabled("red", "flicker", false)
        settings.setCharacterEffectEnabled("red", "idleInterference", false)
        settings.setCharacterParameter("red", "alertDuration", 600)
        const layer = surface.surfaceContent.layer
        compare(layer.enabled, false)
        const undistorted = grabImage(scene).pixel(248, 72)
        surface.triggerAlert()
        if (surface.GraphicsInfo.shaderType !== GraphicsInfo.RhiShader) {
            compare(surface.alertInterference, 0)
            compare(layer.enabled, false)
            return
        }

        tryVerify(() => surface.alertInterference > 0 && layer.enabled)
        tryVerify(() => grabImage(scene).pixel(248, 72) !== undistorted)
        tryCompare(surface, "alertInterference", 0)
        tryCompare(layer, "enabled", false)
        surface.triggerAlert()
        tryVerify(() => surface.alertInterference > 0)
        settings.reducedMotion = true
        tryCompare(surface, "alertInterference", 0)
        surface.triggerAlert()
        compare(layer.enabled, false)
        verify(settings.characterEffectEnabled("red", "alertInterference"))
        settings.reducedMotion = false
        compare(surface.alertInterference, 0)
        surface.triggerAlert()
        tryCompare(layer, "enabled", true)
        surface.visible = false
        tryCompare(layer, "enabled", false)
        surface.visible = true
    }
}
