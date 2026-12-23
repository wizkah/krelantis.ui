import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Crt"
    when: windowShown
    visible: true
    width: 320
    height: 190

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.background

        Ui.UiPanel {
            id: panel
            x: 16
            y: 12
            width: 280
            height: 155
            theme: theme

            headerTools: Rectangle {
                id: foreground
                implicitWidth: 40
                implicitHeight: 20
                color: "#e8ffee"
            }

            Ui.UiSignalSurface {
                id: surface
                width: 210
                height: 94
                theme: theme
                persistenceKey: trace.x

                Rectangle {
                    id: trace
                    x: 26
                    y: 14
                    width: 24
                    height: 71
                    color: "#e8ffee"
                }
            }
        }
    }

    function init() {
        panel.visible = true
        surface.visible = true
        surface.crtSignalEnabled = true
        surface.backgroundColor = "transparent"
        theme.family = "blue"
        trace.x = 26
        settings.reducedMotion = false
        settings.crtEnabled = false
        settings.crtStrength = 1
        settings.panelCrtEnabled = false
        settings.panelCrtShare = 1
        settings.profile = Ui.EffectSettings.Cinematic
        settings.scanlinesEnabled = false
        settings.rollingBandEnabled = false
        settings.crtScanlinesEnabled = false
        settings.crtRollingBandEnabled = false
        settings.persistenceEnabled = true
        settings.persistenceStrength = 1
        surface.persistenceScale = 1
        settings.glowEnabled = false
    }

    function cleanup() {
        settings.profile = Ui.EffectSettings.Off
    }

    function hasShaders() {
        return surface.GraphicsInfo.shaderType === GraphicsInfo.RhiShader
    }

    function captureScene() {
        let image
        verify(scene.grabToImage(result => image = result.image), "Could not request a CRT capture")
        tryVerify(() => image !== undefined)
        return image
    }

    function pixelInSurface(x, y) {
        return surfacePixel(captureScene(), x, y)
    }

    function surfacePixel(image, x, y) {
        const point = surface.mapToItem(scene, x, y)
        return consumerTest.pixelColor(image, Math.round(point.x), Math.round(point.y))
    }

    function test_phosphor_retains_old_trace_then_cools() {
        theme.family = "green"
        const dark = pixelInSurface(90, 38)
        settings.crtEnabled = true
        if (!hasShaders()) {
            compare(surface.phosphorLayer.item, null)
            trace.x = 88
            compare(pixelInSurface(34, 38), dark)
            return
        }

        tryVerify(() => surface.phosphorLayer.item !== null)
        verify(!surface.phosphorTimer.running)
        verify(waitForRendering(scene))
        wait(80)
        trace.x = 88
        verify(surface.phosphorTimer.running)
        verify(waitForRendering(scene))
        const trailingFrame = captureScene()
        verify(!Qt.colorEqual(surfacePixel(trailingFrame, 99, 38), dark))
        verify(!Qt.colorEqual(surfacePixel(trailingFrame, 34, 38), dark))
        tryCompare(surface.phosphorTimer, "running", false)
        compare(pixelInSurface(34, 38), dark)
        settings.reducedMotion = true
        verify(surface.phosphorLayer.item !== null)
        settings.persistenceEnabled = false
        tryCompare(surface.phosphorLayer, "item", null)
    }

    function test_afterglow_strength_scales_lifetime_and_brightness() {
        theme.family = "green"
        settings.crtEnabled = true
        if (!hasShaders())
            return

        tryVerify(() => surface.phosphorLayer.item !== null)
        const full = surface.persistence
        settings.persistenceStrength = 0.5
        fuzzyCompare(surface.persistence, full * full, 0.0001)
        compare(surface.phosphorLayer.item.intensity, 0.5)
        surface.persistenceScale = 0.5
        compare(surface.phosphorLayer.item.intensity, 0.25)
        settings.persistenceStrength = 0
        compare(surface.persistence, 0)
        tryCompare(surface.phosphorLayer, "item", null)
    }

    function test_sync_raster_and_static_mask() {
        const layer = surface.surfaceContent.layer
        settings.crtEnabled = true
        if (!hasShaders()) {
            surface.triggerSyncLoss()
            compare(layer.enabled, false)
            compare(surface.syncLoss.running, false)
            return
        }

        verify(surface.hsync > 0)
        surface.triggerSyncLoss()
        tryCompare(surface.syncLoss, "running", true)
        settings.reducedMotion = true
        tryCompare(surface.syncLoss, "running", false)
        compare(layer.enabled, false)
        settings.reducedMotion = false
        theme.family = "amber"
        tryVerify(() => surface.beam > 0)
        surface.triggerRasterBuild()
        tryCompare(surface.rasterBuild, "running", true)
        tryVerify(() => pixelInSurface(34, 72) !== trace.color)
        tryCompare(surface.rasterBuild, "running", false)

        settings.reducedMotion = true
        compare(surface.beam, 0)
        theme.family = "violet"
        tryVerify(() => surface.mask > 0 && surface.fringing > 0 && layer.enabled)
        tryVerify(() => pixelInSurface(34, 39) !== trace.color)
        const staticMask = pixelInSurface(34, 39)
        wait(80)
        compare(pixelInSurface(34, 39), staticMask)
        settings.crtStrength = 0
        tryCompare(layer, "enabled", false)
    }

    function test_panel_coating_share_and_lifetime() {
        const coating = panel.background.crtOverlay
        const point = foreground.mapToItem(scene, 8, 8)
        const plain = consumerTest.pixelColor(captureScene(), point.x, point.y)
        settings.reducedMotion = true
        settings.crtScanlinesEnabled = true
        surface.crtSignalEnabled = false
        compare(surface.scan, 0)
        compare(surface.hsync, 0)
        settings.panelCrtEnabled = true
        if (!hasShaders()) {
            compare(coating.item, null)
            surface.crtSignalEnabled = true
            return
        }

        tryVerify(() => coating.item !== null)
        verify(consumerTest.pixelColor(captureScene(), point.x, point.y) !== plain)
        compare(foreground.mapToItem(scene, 8, 8), point)
        verify(!coating.animated)
        const overlay = coating.item
        settings.panelCrtShare = 0.2
        compare(coating.share, 0.1)
        compare(coating.item, overlay)
        settings.panelCrtShare = 0
        tryCompare(coating, "item", null)
        settings.panelCrtShare = 2
        compare(coating.share, 1)
        tryVerify(() => coating.item !== null)
        panel.visible = false
        tryCompare(coating, "item", null)
        panel.visible = true
        surface.crtSignalEnabled = true
    }

    function test_signal_and_panel_switches_leave_other_effects_running() {
        settings.scanlinesEnabled = true
        settings.rollingBandEnabled = true
        settings.crtScanlinesEnabled = true
        settings.crtRollingBandEnabled = true
        if (!hasShaders())
            return

        const material = panel.background.children[0].item
        const coating = panel.background.crtOverlay
        verify(material.bandActive)
        const signal = material.children[0]
        const scan = signal.scanlineStrength
        verify(scan > 0)

        settings.crtEnabled = true
        verify(surface.scan > 0 && surface.roll > 0)
        compare(coating.item, null)
        settings.panelCrtEnabled = true
        tryVerify(() => coating.item !== null)
        settings.crtEnabled = false
        compare(surface.scan, 0)
        verify(coating.scan > 0)
        verify(material.bandActive)
        compare(signal.scanlineStrength, scan)

        settings.crtScanlinesEnabled = false
        compare(coating.scan, 0)
        compare(signal.scanlineStrength, scan)

        theme.family = "red"
        const flicker = surface.flicker
        verify(flicker > 0)
        settings.crtStrength = 0
        compare(surface.flicker, flicker)
    }

    function test_scanlines_shade_the_chart_background() {
        surface.backgroundColor = "#241b0e"
        theme.family = "amber"
        settings.crtScanlinesEnabled = true
        settings.reducedMotion = true
        compare(pixelInSurface(125, 40), surface.backgroundColor)
        settings.crtEnabled = true
        if (!hasShaders()) {
            compare(pixelInSurface(125, 40), surface.backgroundColor)
            return
        }

        const image = captureScene()
        const rows = [40, 41, 42, 43].map(row => surfacePixel(image, 125, row).r)
        verify(Math.max(...rows) - Math.min(...rows) > 0.06)
    }
}
