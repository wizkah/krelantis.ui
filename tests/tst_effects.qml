import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Effects"
    when: windowShown
    visible: true
    width: 400
    height: 240

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Rectangle {
        id: backdrop
        anchors.fill: parent
        color: theme.background

        Ui.UiPanel {
            id: panel
            x: 16
            y: 16
            width: 300
            height: 150
            theme: theme

            Ui.UiButton {
                id: button
                y: 85
                theme: theme
                text: "Apply"
            }
        }
    }

    Rectangle {
        id: scene
        anchors.fill: parent
        visible: dialog.visible
        color: "#cc3020"
    }

    Ui.UiDialog {
        id: dialog
        theme: theme
        backdropSource: scene
        title: "Refraction"
        width: 350
        height: 110
        Item {
            implicitWidth: 200
            implicitHeight: 40
        }
    }

    SignalSpy { id: clicks; target: button; signalName: "clicked" }

    function materialLoader() {
        return panel.background.children[0]
    }

    function sample(x, y) {
        return grabImage(backdrop).pixel(panel.x + x, panel.y + y)
    }

    function dialogSample() {
        const root = dialog.background.Window.window.contentItem
        const position = dialog.background.mapToItem(root, 150, 25)
        return grabImage(root).pixel(Math.round(position.x), Math.round(position.y))
    }

    function cleanup() {
        dialog.close()
        settings.profile = Ui.EffectSettings.Off
        tryCompare(dialog, "visible", false)
    }

    function test_dialog_samples_explicit_backdrop() {
        if (consumerTest.softwareRasterizer() && GraphicsInfo.api !== GraphicsInfo.Software)
            skip("Pixel comparison needs a GPU")
        settings.reducedMotion = true
        settings.refractionStrength = 1
        dialog.open()
        tryCompare(dialog, "opened", true)
        const plain = dialogSample()
        const refraction = dialog.background.children[1]
        compare(refraction.item, null)

        settings.profile = Ui.EffectSettings.Cinematic
        settings.scanlineStrength = 0
        settings.glowIntensity = 0
        if (dialog.background.GraphicsInfo.shaderType === GraphicsInfo.RhiShader) {
            tryVerify(() => refraction.item !== null)
            tryVerify(() => dialogSample() !== plain)
            const red = dialogSample()
            scene.color = "#20cc30"
            tryVerify(() => dialogSample() !== red)
            settings.refractionEnabled = false
            tryCompare(refraction, "item", null)
            tryVerify(() => dialogSample() === plain)
            compare(settings.refractionStrength, 1)
            settings.refractionEnabled = true
            tryVerify(() => refraction.item !== null)
        } else {
            compare(refraction.item, null)
            compare(dialogSample(), plain)
        }

        settings.profile = Ui.EffectSettings.Off
        tryCompare(refraction, "item", null)
        tryVerify(() => dialogSample() === plain)
    }

    function test_profiles_parameters_and_fallback() {
        const supportsShaders = panel.GraphicsInfo.shaderType === GraphicsInfo.RhiShader
        settings.glowIntensity = 0.55
        const plain = supportsShaders ? null : sample(220, 32)
        const material = materialLoader()
        compare(material.item, null)
        settings.reducedMotion = true
        settings.scanlineStrength = 1
        settings.profile = Ui.EffectSettings.Balanced

        if (supportsShaders) {
            tryVerify(() => material.item !== null)
            const signal = material.item.children[0]
            compare(signal.scanlineStrength, 1)
            compare(signal.scanlineSpacing, 4)
            settings.scanlineSpacing = 7
            tryCompare(signal, "scanlineSpacing", 7)

            settings.profile = Ui.EffectSettings.Cinematic
            const glow = material.item.children[1]
            tryVerify(() => glow.item !== null)
            const texture = glow.item
            compare(texture.layer.textureSize, Qt.size(128, 128))
            settings.glowIntensity = 0.9
            tryCompare(texture, "opacity", 0.9)
            compare(glow.item, texture)
            settings.glowResolution = 64
            tryCompare(texture.layer, "textureSize", Qt.size(64, 64))

            const phase = signal.phase
            wait(70)
            compare(signal.phase, phase)
            settings.reducedMotion = false
            tryVerify(() => signal.phase !== phase)
            settings.scanlinesEnabled = false
            compare(signal.scanlineStrength, 0)
            verify(signal.bandStrength > 0)
            settings.rollingBandEnabled = false
            compare(signal.bandStrength, 0)
            verify(!signal.visible)
            compare(glow.item, texture)
            settings.glowEnabled = false
            tryCompare(glow, "item", null)
            settings.glowEnabled = true
            tryVerify(() => glow.item !== null)
            compare(glow.item.opacity, 0.9)
            compare(glow.item.layer.textureSize, Qt.size(64, 64))
            settings.scanlinesEnabled = true
            compare(signal.scanlineStrength, 1)
            compare(signal.scanlineSpacing, 7)
            settings.rollingBandEnabled = true
            verify(signal.bandStrength > 0)
            settings.bandSpeed = 0
            tryCompare(signal, "bandStrength", 0)
            const pausedPhase = signal.phase
            wait(70)
            compare(signal.phase, pausedPhase)
            settings.bandSpeed = 0.5
            tryVerify(() => signal.phase !== pausedPhase)

            panel.visible = false
            tryCompare(material, "item", null)
            panel.visible = true
            tryVerify(() => material.item !== null)
            compare(material.item.children[1].item.layer.textureSize, Qt.size(64, 64))
        } else {
            compare(material.item, null)
            settings.profile = Ui.EffectSettings.Cinematic
            compare(material.item, null)
            compare(sample(220, 32), plain)
        }

        clicks.clear()
        mouseClick(button)
        compare(clicks.count, 1)
        settings.profile = Ui.EffectSettings.Off
        tryCompare(material, "item", null)
        if (supportsShaders) {
            settings.reducedMotion = true
            settings.profile = Ui.EffectSettings.Cinematic
            tryVerify(() => material.item !== null)
            compare(material.item.children[1].item.layer.textureSize, Qt.size(64, 64))
            compare(material.item.children[0].bandStrength, 0)
        } else {
            compare(sample(220, 32), plain)
        }
    }
}
