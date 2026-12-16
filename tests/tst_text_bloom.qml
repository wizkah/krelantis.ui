import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "TextBloom"
    when: windowShown
    visible: true
    width: 300
    height: 190

    Ui.EffectSettings { id: settings }
    Ui.Theme { id: theme; effects: settings }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.background

        Ui.UiTitle {
            id: heading
            x: 24
            y: 30
            theme: theme
            text: "Receiver"
        }

        Ui.UiKeyValue {
            id: readout
            x: 24
            y: 110
            theme: theme
            label: "Frequency"
            value: "108.50 MHz"
        }
    }

    function haloPixels(before, after, yMin, yMax) {
        let changed = 0
        const background = before.pixel(0, 0)
        for (let y = yMin; y < yMax; ++y) {
            for (let x = 12; x < 264; ++x) {
                if (before.pixel(x, y) === background && after.pixel(x, y) !== background)
                    ++changed
            }
        }
        return changed
    }

    function verifyGlyphCore(before, after) {
        let foreground = 0
        let brightened = 0
        for (let y = 18; y < 161; ++y) {
            for (let x = 12; x < 264; ++x) {
                if (before.pixel(x, y) === theme.text) {
                    ++foreground
                    const glowing = after.pixel(x, y)
                    verify(glowing.r >= theme.text.r && glowing.g >= theme.text.g && glowing.b >= theme.text.b)
                    if (glowing !== theme.text)
                        ++brightened
                }
            }
        }
        verify(foreground > 50)
        verify(brightened > 20)
    }

    function glyphBounds(image) {
        const background = image.pixel(0, 0)
        const bounds = { right: 0, bottom: 0 }
        for (let y = 8; y < 106; ++y) {
            for (let x = 0; x < 264; ++x) {
                if (image.pixel(x, y) !== background) {
                    bounds.right = Math.max(bounds.right, x)
                    bounds.bottom = y
                }
            }
        }
        return bounds
    }

    function luminance(color) {
        function linear(channel) {
            return channel <= 0.04045 ? channel / 12.92 : Math.pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(color.r) + 0.7152 * linear(color.g) + 0.0722 * linear(color.b)
    }

    function verifyReadoutContrast(plain, glowing) {
        const background = plain.pixel(0, 0)
        let samples = 0
        let weakestContrast = Infinity
        for (let y = 33; y < 93; ++y) {
            for (let x = 24; x < 215; ++x) {
                if (luminance(plain.pixel(x, y)) < 0.7)
                    continue
                const foreground = luminance(glowing.pixel(x, y))
                for (const [dx, dy] of [[-4, 0], [4, 0], [0, -4], [0, 4]]) {
                    if (plain.pixel(x + dx, y + dy) !== background)
                        continue
                    const adjacent = luminance(glowing.pixel(x + dx, y + dy))
                    weakestContrast = Math.min(weakestContrast, (foreground + 0.05) / (adjacent + 0.05))
                    ++samples
                }
            }
        }
        verify(samples > 100)
        verify(weakestContrast >= 3, "Readout contrast was " + weakestContrast)
    }

    function test_text_and_readout_emit_with_bloom() {
        if (consumerTest.softwareRasterizer() && GraphicsInfo.api !== GraphicsInfo.Software)
            skip("Pixel comparison needs a GPU")
        const title = heading.children[1].children[0]
        const value = readout.children[1]
        const initialWidth = heading.implicitWidth
        const plain = grabImage(scene)
        const supportsShaders = heading.GraphicsInfo.shaderType === GraphicsInfo.RhiShader

        settings.bloomEnabled = true
        settings.bloomIntensity = 0.9
        settings.profile = Ui.EffectSettings.Balanced
        tryVerify(() => (title.bloomRenderer !== null) === supportsShaders)
        tryVerify(() => (value.bloomRenderer !== null) === supportsShaders)

        if (supportsShaders) {
            tryVerify(() => haloPixels(plain, grabImage(scene), 18, 84) > 40)
            const glowing = grabImage(scene)
            verify(haloPixels(plain, glowing, 122, 161) > 40)
            verifyGlyphCore(plain, glowing)
            const renderer = title.bloomRenderer
            const sourceRect = renderer.captureRect
            settings.bloomRadius = 20
            compare(renderer.captureRect, sourceRect)
            compare(title.bloomRenderer, renderer)
            const originalTextureWidth = renderer.targetSize.width
            settings.bloomResolution = 0.5
            compare(renderer.resolution, 0.5)
            verify(renderer.targetSize.width > originalTextureWidth)
            settings.reducedMotion = true
            verify(title.bloomRenderer && value.bloomRenderer)
            heading.visible = false
            tryCompare(title, "bloomRenderer", null)
            heading.visible = true
            tryVerify(() => title.bloomRenderer !== null)
            settings.bloomIntensity = 0
            tryCompare(title, "bloomRenderer", null)
            tryCompare(value, "bloomRenderer", null)
            settings.bloomIntensity = 0.9
            tryVerify(() => title.bloomRenderer !== null)
        } else {
            compare(haloPixels(plain, grabImage(scene), 18, 161), 0)
        }

        compare(heading.implicitWidth, initialWidth)
        compare(heading.Accessible.name, "Receiver")
        compare(readout.Accessible.name, "Frequency: 108.50 MHz")
        settings.profile = Ui.EffectSettings.Off
        tryCompare(title, "bloomRenderer", null)
        tryCompare(value, "bloomRenderer", null)
        tryVerify(() => haloPixels(plain, grabImage(scene), 18, 161) === 0)

        if (supportsShaders) {
            heading.variant = Ui.UiTitle.Readout
            heading.text = "I"
            settings.bloomRadius = 14
            const sharp = glyphBounds(grabImage(scene))
            verify(sharp.right > 24 && sharp.bottom > 30)
            settings.bloomStreakEnabled = false
            settings.profile = Ui.EffectSettings.Cinematic
            tryVerify(() => title.bloomRenderer !== null && glyphBounds(grabImage(scene)).right > sharp.right)
            const withoutStreak = glyphBounds(grabImage(scene))
            const renderer = title.bloomRenderer
            compare(renderer.streak, 0)
            settings.bloomStreakEnabled = true
            compare(title.bloomRenderer, renderer)
            compare(renderer.streakLength, 90)
            compare(renderer.streak, 0.55)
            compare(renderer.streakSoftness, 0)
            tryVerify(() => {
                const glowing = glyphBounds(grabImage(scene))
                return glowing.right > withoutStreak.right + 5
            })
            theme.family = "green"
            compare(renderer.streak, 0)

            settings.bloomStreakEnabled = false
            theme.family = "violet"
            const violetBloom = glyphBounds(grabImage(scene))
            settings.bloomStreakEnabled = true
            compare(renderer.streakLength, 38)
            compare(renderer.streakSoftness, 3.5)
            tryVerify(() => glyphBounds(grabImage(scene)).right > violetBloom.right + 3)
            settings.bloomStreakEnabled = false
            compare(renderer.streak, 0)

            heading.text = "141.80"
            settings.bloomStreakEnabled = true
            settings.bloomIntensity = 1.5
            for (const family of ["blue", "violet"]) {
                theme.family = family
                settings.bloomEnabled = false
                tryCompare(title, "bloomRenderer", null)
                verify(waitForRendering(scene))
                const plainReadout = grabImage(scene)
                settings.bloomEnabled = true
                tryVerify(() => title.bloomRenderer !== null)
                verify(waitForRendering(scene))
                verifyReadoutContrast(plainReadout, grabImage(scene))
            }
        }
    }
}
