import QtQuick
import QtQuick.Templates as Controls
import QtTest
import ".." as Gallery

TestCase {
    name: "Gallery"
    // The sample owns its own Window rather than using the test runner's view.
    when: gallery.visible

    Gallery.Main {
        id: gallery
        width: minimumWidth
        height: minimumHeight
    }

    function find(container, predicate) {
        for (const child of container.children) {
            if (predicate(child))
                return child
            const match = find(child, predicate)
            if (match)
                return match
        }
        return null
    }

    function named(name) {
        const item = find(gallery.contentItem, child => !child.Accessible.ignored && child.Accessible.name === name)
        verify(item, "Missing control: " + name)
        return item
    }

    function dialogOpener() {
        const opener = find(gallery.contentItem, item => item.text === "Open dialog" && item.clicked !== undefined)
        verify(opener)
        return opener
    }

    function openPage(index) {
        const navigation = named("Components")
        tryVerify(() => navigation.itemAt(index) !== null)
        mouseClick(navigation.itemAt(index))
        tryCompare(navigation, "currentIndex", index)
        verify(waitForPolish(gallery))
    }

    function fitsWindow(item) {
        const position = item.mapToItem(gallery.contentItem, 0, 0)
        return position.x >= 0 && position.y >= 0
            && position.x + item.width <= gallery.width
            && position.y + item.height <= gallery.height
    }

    function init() {
        gallery.requestActivate()
        tryCompare(gallery, "active", true)
        named("Signal surface").theme.effects.profile = 0
        named("Components").setCurrentIndex(0)
        named("Effects sections").setCurrentIndex(0)
        named("Colour family").currentIndex = 0
        verify(waitForPolish(gallery))
    }

    function initTestCase() {
        openPage(12)
        tryCompare(named("Effect profile"), "currentIndex", 2)
        mouseClick(named("Effects sections").itemAt(1))
        tryCompare(named("Grid mode"), "currentIndex", 2)
    }

    function cleanupTestCase() {
        gallery.hide()
        wait(0)
    }

    function cleanup() {
        named("Signal surface").theme.effects.profile = 0
    }

    function test_component_pages_at_minimum_size() {
        const controls = [
            find(gallery.contentItem, item => item.text === "Primary" && item.clicked !== undefined),
            named("Display name"),
            named("Sync mode"),
            find(gallery.contentItem, item => item.text === "Notifications" && item.toggled !== undefined),
            named("Workspace tabs"),
            named("Recent events"),
            named("Session settings"),
            dialogOpener(),
            named("Connection states"),
            named("Rendering metrics"),
            named("Signal level"),
            named("Background tasks"),
            named("Signal surface"),
            named("Presence markers"),
            named("Context menu"),
            named("Tooltips"),
            named("Measurement instruments")
        ]
        const navigation = named("Components")
        compare(navigation.count, controls.length)
        compare(navigation.Accessible.description, "Interactive demos")
        const heading = find(gallery.contentItem, item => item.Accessible.role === Accessible.Heading
                             && !item.Accessible.ignored)
        verify(heading)
        for (let page = 0; page < controls.length; ++page) {
            openPage(page)
            const entry = navigation.model[page]
            compare(heading.Accessible.name, entry.label)
            verify(entry.subtitle.length > 0)
            compare(heading.Accessible.description, entry.subtitle)
            verify(fitsWindow(heading))
            verify(fitsWindow(named("Colour family")))
            tryCompare(controls[page], "visible", true)
            const control = controls[page]
            const position = control.mapToItem(gallery.contentItem, 0, 0)
            tryVerify(() => fitsWindow(control), 5000, entry.label + " " + position + " " + control.width + " × " + control.height)
            for (let other = 0; other < controls.length; ++other) {
                if (other !== page)
                    verify(!controls[other].visible)
            }
        }

        openPage(0)
        const overrides = find(gallery.contentItem, item => item.text === "Local overrides")
        verify(overrides)
        tryVerify(() => fitsWindow(overrides.parent.parent))
    }

    function test_symbol_samples_fit_and_respond() {
        openPage(4)
        const bottom = named("Bottom navigation")
        tryVerify(() => fitsWindow(bottom))
        mouseClick(bottom.itemAt(2))
        compare(bottom.currentIndex, 2)
        verify(named("Settings").width >= 44)
    }

    function test_page_state_and_shared_family_data() {
        return [
            { tag: "green", family: "green" },
            { tag: "neutral", family: "neutral" }
        ]
    }

    function test_page_state_and_shared_family(data) {
        openPage(1)
        const editor = named("Display name")
        editor.text = "Gallery test"

        openPage(5)
        const list = named("Recent events")
        const palette = named("Colour family")
        const index = palette.indexOfValue(data.family)
        verify(index >= 0)
        mouseClick(palette)
        tryCompare(palette.popup, "visible", true)
        verify(waitForPolish(gallery))
        const choices = palette.popup.contentItem
        tryVerify(() => {
            const option = choices.itemAtIndex(index)
            return option && choices.height > 0 && fitsWindow(option)
        })
        mouseClick(choices.itemAtIndex(index))
        tryCompare(palette, "currentValue", data.family)
        compare(list.theme.family, data.family)

        openPage(6)
        compare(named("Session settings").theme.family, data.family)

        openPage(7)
        compare(dialogOpener().theme.family, data.family)

        openPage(1)
        compare(editor.text, "Gallery test")
        compare(editor.theme.family, data.family)
    }

    function test_panel_header_action() {
        openPage(6)
        const panel = named("Session settings")
        const notifications = find(panel, item => item.text === "Session notifications" && item.toggled !== undefined)
        const reset = find(panel, item => item.text === "Reset" && item.clicked !== undefined)
        verify(notifications && reset)
        compare(notifications.checked, true)
        mouseClick(notifications)
        compare(notifications.checked, false)
        mouseClick(reset)
        compare(notifications.checked, true)
        tryVerify(() => fitsWindow(named("Notification summary")))
    }

    function test_dialog_confirmation() {
        openPage(7)
        const opener = dialogOpener()
        mouseClick(opener)

        const overlay = opener.Controls.Overlay.overlay
        const cancel = find(overlay, item => item.text === "Cancel" && item.clicked !== undefined)
        verify(cancel)
        tryCompare(cancel, "activeFocus", true)
        verify(fitsWindow(cancel))
        mouseClick(cancel)
        tryCompare(cancel, "visible", false)
        verify(opener.activeFocus)

        keyClick(Qt.Key_Space)
        const confirm = find(overlay, item => item.text === "Restore defaults" && item.clicked !== undefined)
        verify(confirm)
        tryCompare(confirm, "visible", true)
        verify(fitsWindow(confirm))
        mouseClick(confirm)
        tryCompare(confirm, "visible", false)
        verify(opener.activeFocus)
    }

    function test_metrics_update_and_wrap() {
        openPage(9)
        const panel = named("Rendering metrics")
        const fps = named("FPS: 60")
        const frameTime = find(panel, item => item.label === "Frame time")
        const graphicsApi = named("Graphics API: Direct3D 11")
        const load = find(panel, item => item.text === "Simulate load" && item.toggled !== undefined)
        const narrow = find(panel, item => item.text === "Narrow layout" && item.toggled !== undefined)
        verify(frameTime && load && narrow)
        compare(graphicsApi.y, fps.y)
        const initialFrameTime = frameTime.value

        mouseClick(load)
        compare(fps.Accessible.name, "FPS: 42")
        verify(frameTime.value !== initialFrameTime)
        compare(frameTime.Accessible.name, "Frame time: " + frameTime.value)

        mouseClick(narrow)
        tryVerify(() => graphicsApi.y > fps.y)
        compare(named("FPS: 42"), fps)
        compare(named("Graphics API: Direct3D 11"), graphicsApi)
        verify(fitsWindow(graphicsApi))
        const temperature = named("Processor temperature: 72 °C")
        const throughput = named("Throughput: 960 MB/s")
        tryVerify(() => temperature.children[0].lineCount > 1)
        const edge = throughput.x + throughput.width
        compare(temperature.x + temperature.width, edge)
        mouseClick(load)
        compare(named("Throughput: 1.2 GB/s"), throughput)
        compare(throughput.x + throughput.width, edge)
    }

    function test_slider_changes_live_readout() {
        openPage(10)
        const gain = named("Stepped gain (5 dB)")
        const continuous = named("Continuous gain")
        verify(fitsWindow(gain))
        verify(fitsWindow(continuous))
        compare(gain.from, -60)
        compare(gain.to, 0)
        compare(gain.stepSize, 5)
        gain.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        compare(gain.value, -25)
        verify(named("Stepped gain (5 dB): -25 dB").visible)
        mouseClick(gain, gain.width - gain.rightPadding - gain.handle.width / 2, gain.height / 2)
        compare(gain.value, 0)
        verify(named("Stepped gain (5 dB): 0 dB").visible)

        compare(continuous.stepSize, 0)
        const travel = continuous.availableWidth - continuous.handle.width
        const start = continuous.leftPadding + continuous.handle.width / 2
        const x = Math.round(start + 0.63 * travel)
        mouseClick(continuous, x, continuous.height / 2)
        verify(Math.abs(continuous.value - continuous.valueAt((x - start) / travel)) < 0.001)
        verify(!Number.isInteger(continuous.value))
        compare(gain.value, 0)
    }

    function test_progress_reduced_motion() {
        openPage(11)
        const discovery = named("Searching for devices")
        const download = named("Download")
        const motion = find(gallery.contentItem, item => item.visible
                           && item.text === "Reduced motion" && item.toggled !== undefined)
        verify(motion)
        verify(!download.indeterminate)
        compare(download.value, 60)
        verify(discovery.indeterminate)
        verify(fitsWindow(motion))

        mouseClick(motion)
        verify(discovery.reducedMotion)
        const fill = discovery.contentItem.children[0]
        verify(fill.width > 0)
        const reducedMotionX = fill.x
        tryVerify(() => fill.x !== reducedMotionX)
        mouseClick(motion)
        verify(!discovery.reducedMotion)
    }

    function test_effect_settings_live_and_committed() {
        openPage(12)
        const effects = named("Signal surface").theme.effects
        const glow = named("Glow intensity")
        const resolution = named("Glow resolution")
        const selected = named("Effect profile")
        compare(selected.currentIndex, 0)
        compare(effects.glowIntensity, 0.55)
        compare(effects.glowResolution, 128)

        for (const [label, key] of [
            ["Scanlines", "scanlinesEnabled"], ["Rolling band", "rollingBandEnabled"],
            ["Glow", "glowEnabled"], ["Refraction", "refractionEnabled"]
        ]) {
            const toggle = named(label)
            verify(fitsWindow(toggle))
            verify(toggle.checked)
            mouseClick(toggle)
            verify(!effects[key])
            toggle.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Space)
            verify(effects[key])
        }

        const cinematic = selected.itemAt(2)
        tryVerify(() => cinematic && cinematic.height > 0 && fitsWindow(cinematic))
        mouseClick(cinematic)
        tryCompare(effects, "profile", 2)

        mousePress(glow, glow.handle.x + glow.handle.width / 2, glow.height / 2)
        mouseMove(glow, glow.width - 30, glow.height / 2)
        verify(effects.glowIntensity > 0.8)
        mouseRelease(glow, glow.width - 30, glow.height / 2)

        mousePress(resolution, resolution.handle.x + resolution.handle.width / 2, resolution.height / 2)
        mouseMove(resolution, resolution.width - 30, resolution.height / 2)
        verify(resolution.position > 0.8)
        compare(effects.glowResolution, 128)
        mouseRelease(resolution, resolution.width - 30, resolution.height / 2)
        verify(effects.glowResolution > 400)
        resolution.forceActiveFocus(Qt.TabFocusReason)
        const committed = effects.glowResolution
        keyClick(Qt.Key_Left)
        compare(effects.glowResolution, committed - 32)

        const preview = find(gallery.contentItem, item => item.visible && item.text === "Preview dialog material")
        verify(preview)
        verify(fitsWindow(preview))
        mouseClick(preview)
        const close = find(gallery.contentItem, item => item.visible && item.text === "Close"
                          && item.clicked !== undefined)
        verify(close)
        tryCompare(close, "activeFocus", true)
        keyClick(Qt.Key_Escape)
        tryCompare(close, "visible", false)
        verify(preview.activeFocus)
        effects.profile = 0
    }

    function test_wheel_keeps_page_stationary() {
        openPage(5)
        const list = named("Recent events")
        list.positionViewAtBeginning()
        const listStart = list.mapToItem(gallery.contentItem, 0, 0)
        const contentStart = list.contentY
        const empty = named("Unread events")
        const emptyStart = empty.mapToItem(gallery.contentItem, 0, 0)
        const emptyContentStart = empty.contentY

        for (let tick = 0; tick < 4; ++tick)
            mouseWheel(list, 100, 50, 0, -120)
        tryVerify(() => list.contentY > contentStart && !list.moving)

        const contentEnd = list.contentY
        for (let tick = 0; tick < 4; ++tick)
            mouseWheel(list, 100, 50, 0, 120)
        tryVerify(() => list.contentY < contentEnd && !list.moving)

        compare(list.mapToItem(gallery.contentItem, 0, 0), listStart)
        compare(empty.mapToItem(gallery.contentItem, 0, 0), emptyStart)
        compare(empty.contentY, emptyContentStart)
        compare(named("Components").currentIndex, 5)
    }

    function test_grid_settings_and_reset() {
        openPage(12)
        const sections = named("Effects sections")
        sections.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        compare(sections.currentIndex, 1)

        const preview = named("Grid preview")
        const mode = named("Grid mode")
        const alignment = named("Grid alignment")
        const spacing = named("Grid spacing")
        const reset = find(gallery.contentItem, item => item.visible && item.text === "Reset grid")
        const offset = find(gallery.contentItem, item => item.visible && item.text === "Offset preview")
        for (const control of [preview, mode, alignment, spacing, reset, offset])
            tryVerify(() => fitsWindow(control))

        mouseClick(mode.itemAt(1))
        compare(preview.theme.effects.gridMode, 1)
        mouseClick(alignment.itemAt(2))
        compare(preview.theme.effects.gridAlignment, 2)
        spacing.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        compare(preview.theme.effects.gridSpacing, 21)
        const initialX = preview.x
        mouseClick(offset)
        tryVerify(() => preview.x > initialX)
        mouseClick(reset)
        compare(alignment.currentIndex, 0)
        compare(spacing.value, 20)
        compare(mode.currentIndex, 1)

        mouseClick(mode.itemAt(0))
        mouseClick(sections.itemAt(0))
        tryCompare(sections, "activeFocus", true)
        verify(!preview.visible)
    }

    function test_lighting_controls_and_committed_resolution() {
        openPage(12)
        const sections = named("Effects sections")
        const profile = named("Effect profile")
        mouseClick(profile.itemAt(1))
        mouseClick(sections.itemAt(2))
        const resolution = named("Bloom resolution")
        const preview = find(gallery.contentItem, item => item.visible && item.Accessible.name === "Material preview")
        const bloom = find(gallery.contentItem, item => item.visible && item.text === "Bloom")
        tryVerify(() => fitsWindow(bloom) && fitsWindow(resolution) && fitsWindow(preview))
        const settings = preview.theme.effects
        compare(settings.bloomIntensity, 0.55)
        compare(settings.bloomRadius, 8)
        settings.bloomEnabled = false
        mouseClick(bloom)
        compare(settings.bloomEnabled, true)
        compare(settings.bloomResolution, 0.25)
        mousePress(resolution, resolution.handle.x + resolution.handle.width / 2, resolution.height / 2)
        mouseMove(resolution, resolution.width - 15, resolution.height / 2)
        verify(resolution.position > 0.8)
        compare(settings.bloomResolution, 0.25)
        mouseRelease(resolution, resolution.width - 15, resolution.height / 2)
        compare(settings.bloomResolution, 1)

        const increase = named("Increase frequency")
        tryVerify(() => increase.visible && fitsWindow(increase))
        mouseClick(increase)
        verify(named("141.85").visible)
        mouseClick(named("Decrease frequency"))
        verify(named("141.80").visible)

        mouseClick(sections.itemAt(3))
        const blur = named("Glass blur")
        tryVerify(() => blur.visible && fitsWindow(blur))
        blur.forceActiveFocus(Qt.TabFocusReason)
        const initialBlur = settings.glassBlur
        keyClick(Qt.Key_Right)
        verify(settings.glassBlur > initialBlur)

        mouseClick(sections.itemAt(4))
        const event = named("Event")
        tryVerify(() => event.visible && fitsWindow(event) && event.checked)
        const trigger = find(gallery.contentItem, item => item.visible && item.text === "Trigger signal")
        verify(trigger)
        tryVerify(() => fitsWindow(trigger))
        mouseClick(trigger)

        mouseClick(sections.itemAt(0))
        verify(!preview.visible)
        settings.bloomEnabled = false
        settings.profile = 0
    }

    function test_effect_sections_keep_profile_and_selection() {
        openPage(12)
        const sections = named("Effects sections")
        const profile = named("Effect profile")
        const motion = find(gallery.contentItem, item => item.visible && item.text === "Reduced motion")
        tryVerify(() => fitsWindow(sections) && fitsWindow(profile) && fitsWindow(motion))
        compare(sections.count, 7)

        mouseClick(profile.itemAt(1))
        const previousMotion = motion.checked
        mouseClick(motion)
        tryCompare(profile, "currentIndex", 1)
        compare(motion.checked, !previousMotion)

        sections.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_End)
        tryCompare(sections, "currentIndex", 6)
        verify(named("CRT preview").visible)
        keyClick(Qt.Key_Left)
        tryCompare(sections, "currentIndex", 5)
        verify(named("Colour character").visible)
        keyClick(Qt.Key_Left)
        tryCompare(sections, "currentIndex", 4)
        verify(named("Signal interference").visible)
        keyClick(Qt.Key_Left)
        tryCompare(sections, "currentIndex", 3)
        verify(named("Glass material").visible)
        compare(profile.currentIndex, 1)
        compare(motion.checked, !previousMotion)

        openPage(0)
        verify(!sections.visible)
        openPage(12)
        compare(sections.currentIndex, 3)
        verify(named("Glass material").visible)
        mouseClick(profile.itemAt(0))
        mouseClick(motion)
    }

    function test_effects_are_visible_across_sections() {
        openPage(12)
        const sections = named("Effects sections")
        const profile = named("Effect profile")
        const signal = named("Signal surface")
        const settings = signal.theme.effects
        const pageTitle = find(gallery.contentItem, item => item.visible && item.text === "Effects"
                              && item.bloomRenderer !== undefined)
        verify(pageTitle)
        const supportsShaders = signal.GraphicsInfo.shaderType === GraphicsInfo.RhiShader
        mouseClick(profile.itemAt(2))
        mouseClick(sections.itemAt(2))
        compare(settings.bloomIntensity, 0.9)
        compare(settings.bloomRadius, 14)
        compare(settings.bloomResolution, 0.5)
        const bloom = find(gallery.contentItem, item => item.visible && item.text === "Bloom")
        verify(bloom.checked)
        mouseClick(bloom)
        tryCompare(pageTitle, "bloomRenderer", null)
        mouseClick(bloom)
        tryVerify(() => (pageTitle.bloomRenderer !== null) === supportsShaders)
        const streak = find(gallery.contentItem, item => item.visible && item.text === "Streak")
        verify(streak.checked)
        mouseClick(streak)
        compare(settings.bloomStreakEnabled, false)
        if (supportsShaders)
            compare(pageTitle.bloomRenderer.streak, 0)
        mouseClick(streak)
        verify(settings.bloomStreakEnabled)

        mouseClick(sections.itemAt(3))
        const transparency = find(gallery.contentItem, item => item.visible && item.text === "Transparency")
        verify(transparency.checked)
        mouseClick(transparency)
        verify(!settings.transparencyEnabled)
        mouseClick(transparency)
        mouseClick(sections.itemAt(1))
        const grid = named("Grid preview")
        tryVerify(() => grid.visible)
        verify(grid.backdropSource)
        tryCompare(grid.background, "usesGlassCapture", supportsShaders)
        compare(pageTitle.bloomRenderer !== null, supportsShaders)

        mouseClick(sections.itemAt(0))
        tryCompare(signal.background, "usesGlassCapture", supportsShaders)
        verify(settings.bloomEnabled && settings.transparencyEnabled)
        settings.bloomEnabled = false
        settings.transparencyEnabled = false
        settings.profile = 0
    }

    function test_character_switches_and_shared_strength() {
        openPage(12)
        const sections = named("Effects sections")
        mouseClick(sections.itemAt(5))
        mouseClick(named("Effect profile").itemAt(2))
        const preview = named("Character preview")
        const settings = preview.theme.effects
        const strength = named("Character strength")
        const family = named("Colour family")
        const digits = named("141.80")
        tryVerify(() => fitsWindow(strength) && fitsWindow(preview) && fitsWindow(digits))
        verify(!find(gallery.contentItem, item => item.visible && (item.title === "Blue" || item.title === "Violet")))
        const position = digits.mapToItem(gallery.contentItem, 0, 0)
        for (const [index, familyName, action] of [
            [1, "green", "Acquire signal"], [2, "amber", "Start measurement"], [3, "red", "Raise error"],
            [4, "violet", ""], [5, "neutral", ""], [0, "blue", ""]
        ]) {
            family.currentIndex = index
            tryCompare(preview.theme, "family", familyName)
            verify(waitForPolish(gallery))
            compare(digits.mapToItem(gallery.contentItem, 0, 0), position)
            if (action)
                verify(named(action).visible)
        }

        const streak = find(gallery.contentItem, item => item.visible && item.text === "Streak")
        verify(streak.checked)
        mouseClick(streak)
        verify(!settings.characterEffectEnabled("blue", "streak"))
        verify(settings.characterEffectEnabled("violet", "streak"))

        strength.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Left)
        fuzzyCompare(settings.characterStrength, 0.95, 0.0001)
        family.currentIndex = 4
        tryCompare(preview.theme, "family", "violet")
        verify(waitForPolish(gallery))
        const depth = find(gallery.contentItem, item => item.visible && item.text === "Depth")
        verify(depth)
        tryVerify(() => depth.width > 0 && depth.height > 0 && fitsWindow(depth))
        verify(depth.checked)
        mouseClick(depth)
        tryCompare(depth, "checked", false)
        mouseClick(depth)
        tryCompare(depth, "checked", true)
        verify(settings.characterEffectEnabled("violet", "depth"))
        verify(!settings.supportsCharacterEffect("blue", "depth"))
        const gridSpacing = named("Depth grid spacing")
        verify(fitsWindow(gridSpacing))
        compare(gridSpacing.value, 8)
        gridSpacing.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Left)
        compare(settings.characterParameter("violet", "depthSpacing"), 7)
        const parallax = named("Parallax strength")
        verify(fitsWindow(parallax))
        verify(fitsWindow(named("Material strength")))
        parallax.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        compare(settings.violetParallaxStrength, 3.5)
        settings.violetParallaxStrength = 3
        compare(settings.characterParameterRange("blue", "depthSpacing"), null)
        family.currentIndex = 0
        tryCompare(preview.theme, "family", "blue")
        verify(!find(gallery.contentItem, item => item.visible && item.Accessible.name === "Depth grid spacing"))
        const length = named("Streak length")
        compare(length.value, 90)
        family.currentIndex = 4
        tryCompare(preview.theme, "family", "violet")
        compare(named("Depth grid spacing").value, 7)

        settings.setCharacterEffectEnabled("violet", "depth", false)
        settings.setCharacterEffectEnabled("blue", "streak", true)
        settings.characterParameters = ({})
        settings.characterStrength = Qt.binding(() => settings.profile === 2 ? 1 : 0.8)
        settings.profile = 0
    }

    function test_cinematic_interference_groups() {
        openPage(12)
        mouseClick(named("Effect profile").itemAt(2))
        const settings = named("Signal surface").theme.effects
        compare(settings.gridMode, 2)
        verify(settings.ambientEnabled && settings.ambientDynamic && settings.bloomEnabled)
        verify(settings.transparencyEnabled && settings.dispersionEnabled && settings.parallaxEnabled)
        verify(settings.crtEnabled && settings.panelCrtEnabled)
        verify(settings.characterEffectEnabled("violet", "depth") && settings.characterEffectEnabled("violet", "material"))
        mouseClick(named("Effects sections").itemAt(4))

        const event = named("Event")
        const continuous = named("Continuous")
        verify(event.checked && continuous.checked)
        const configurations = [
            ["Event", "Interference", "Interference strength", "interferenceEnabled", "interferenceAmount", true, 0.8, 0.01],
            ["Event", "Noise", "Noise strength", "noiseEnabled", "noiseAmount", false, 0.05, 0.005],
            ["Event", "Scan sweep", "Sweep intensity", "scanSweepEnabled", "scanSweepIntensity", true, 0.55, 0.05],
            ["Continuous", "Interference", "Interference strength", "continuousInterferenceEnabled", "continuousInterferenceAmount", false, 0.2, 0.01],
            ["Continuous", "Noise", "Noise strength", "continuousNoiseEnabled", "continuousNoiseAmount", true, 0.035, 0.005],
            ["Continuous", "Scan sweep", "Sweep intensity", "continuousScanSweepEnabled", "continuousScanSweepIntensity", false, 0.55, 0.05]
        ]
        for (const [group, label, amountLabel, toggleKey, amountKey, checked, value, step] of configurations) {
            const toggle = named(group + " " + label)
            const slider = named(group + " " + amountLabel)
            verify(fitsWindow(toggle) && fitsWindow(slider))
            compare(toggle.checked, checked)
            fuzzyCompare(slider.value, value, 0.0001)
            mouseClick(toggle)
            compare(settings[toggleKey], !checked)
            slider.forceActiveFocus(Qt.TabFocusReason)
            keyClick(Qt.Key_Right)
            fuzzyCompare(settings[amountKey], value + step, 0.0001)
        }

        mouseClick(event)
        verify(!settings.eventEffectsEnabled && settings.continuousEffectsEnabled)
        mouseClick(continuous)
        verify(!settings.eventEffectsEnabled && !settings.continuousEffectsEnabled)
        mouseClick(event)
        verify(settings.eventEffectsEnabled && !settings.continuousEffectsEnabled)
        for (const [group, label, amountLabel, toggleKey, amountKey, checked, value, step] of configurations) {
            compare(settings[toggleKey], !checked)
            fuzzyCompare(settings[amountKey], value + step, 0.0001)
        }
        settings.profile = 0
    }

    function test_red_error_and_interference_controls() {
        openPage(12)
        mouseClick(named("Effects sections").itemAt(5))
        mouseClick(named("Effect profile").itemAt(2))
        named("Colour family").currentIndex = 3
        const preview = named("Character preview")
        tryCompare(preview.theme, "family", "red")
        verify(waitForPolish(gallery))
        const settings = preview.theme.effects
        const action = named("Raise error")
        const flicker = find(gallery.contentItem, item => item.visible && item.text === "Flicker")
        const idle = find(gallery.contentItem, item => item.visible && item.text === "Idle interference")
        const error = find(gallery.contentItem, item => item.visible && item.text === "Error interference")
        const duration = named("Error duration")
        for (const control of [action, flicker, idle, error, duration])
            verify(control && fitsWindow(control))
        verify(flicker.checked && idle.checked && error.checked)
        mouseClick(flicker)
        verify(!settings.characterEffectEnabled("red", "flicker"))
        mouseClick(idle)
        verify(!settings.characterEffectEnabled("red", "idleInterference"))
        compare(duration.value, 220)
        mouseClick(action)
        tryVerify(() => named("Signal errors: 1").visible)

        settings.characterOverrides = ({})
        settings.profile = 0
    }

    function test_crt_controls_and_family_support() {
        openPage(12)
        mouseClick(named("Effects sections").itemAt(6))
        mouseClick(named("Effect profile").itemAt(2))
        verify(waitForPolish(gallery))
        const scope = named("Signal waveform")
        const settings = scope.theme.effects
        const strength = named("CRT strength")
        const panelAmount = named("Panel amount")
        const panelCrt = named("Panel CRT")
        compare(strength.from, 0)
        compare(strength.to, 1.5)
        compare(panelAmount.from, 0)
        compare(panelAmount.to, 2)
        compare(scope.height, 88)
        compare(scope.persistenceSource.height, 76)
        compare(scope.backgroundColor, "#8c0d172c")
        const preview = find(gallery.contentItem, item => item.visible && item.objectName === "crtPreview")
        const configuration = find(gallery.contentItem, item => item.visible && item.objectName === "crtSettings")
        compare(preview.height, 156)
        compare(configuration.y, preview.y + preview.height + 12)
        const enabled = named("Enable CRT")
        const hsync = find(gallery.contentItem, item => item.visible && item.text === "HSync")
        const mask = find(gallery.contentItem, item => item.visible && item.text === "Shadow mask")
        for (const control of [enabled, scope, named("CRT settings"), strength, panelAmount, hsync, mask])
            verify(control && fitsWindow(control))

        verify(settings.crtEnabled && settings.panelCrtEnabled)
        mouseClick(panelCrt)
        tryCompare(settings, "panelCrtEnabled", false)
        verify(settings.crtEnabled)
        mouseClick(panelCrt)
        mouseClick(enabled)
        tryCompare(settings, "crtEnabled", false)
        tryCompare(settings, "panelCrtEnabled", true)
        mouseClick(enabled)
        tryCompare(settings, "crtEnabled", true)
        verify(hsync.enabled && !mask.enabled)
        strength.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Left)
        fuzzyCompare(settings.crtStrength, 0.95, 0.0001)
        verify(settings.characterStrength !== settings.crtStrength)
        panelAmount.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        fuzzyCompare(settings.panelCrtShare, 1.05, 0.0001)
        named("Colour family").currentIndex = 4
        tryVerify(() => !hsync.enabled && mask.enabled)
        compare(scope.backgroundColor, "#8c17132d")
        verify(waitForPolish(gallery))
        mouseClick(mask)
        verify(!settings.shadowMaskEnabled)
        mouseClick(mask)
        const step = find(gallery.contentItem, item => item.visible && item.text === "Step signal")
        const previousFrame = scope.persistenceKey
        mouseClick(step)
        compare(scope.persistenceKey, previousFrame + 1)

        settings.crtEnabled = false
        settings.panelCrtEnabled = false
        settings.crtStrength = 1
        settings.panelCrtShare = 1
        settings.profile = 0
    }
}
