.pragma library

// Starting values; semantic roles are resolved by Theme.qml.
var availableFonts = Qt.fontFamilies()

var grid = Object.freeze({ spacing: 20, minorOpacity: 0.16, majorOpacity: 0.22, majorEvery: 4 })
var depthParallax = Object.freeze({ distance: 3, maximum: 12, far: -1.6, middle: 0.4, near: 0.8 })

var neutralBloom = Object.freeze({ radius: 1, hardness: 0, gain: 1, streak: 0, streakLength: 0 })
var familyBloom = Object.freeze({
    blue: Object.freeze({ radius: 0.7, hardness: 0.55, gain: 1.1, streak: 0.55, streakLength: 90 }),
    green: Object.freeze({ radius: 1.25, hardness: 0, gain: 1.1, streak: 0, streakLength: 0 }),
    amber: Object.freeze({ radius: 0.9, hardness: 0, gain: 1, streak: 0, streakLength: 0 }),
    red: Object.freeze({ radius: 0.6, hardness: 0.8, gain: 1.25, streak: 0, streakLength: 0 }),
    violet: Object.freeze({ radius: 1.2, hardness: 0, gain: 1, streak: 0.28, streakLength: 38, streakSoftness: 3.5 })
})

function bloomCharacter(family) {
    return Object.prototype.hasOwnProperty.call(familyBloom, family) ? familyBloom[family] : neutralBloom
}

var familyEffects = Object.freeze({
    blue: Object.freeze({ edgeRefraction: 2.5 }),
    green: Object.freeze({ pulse: 0.4, pulseRate: 0.35, lock: 1, lockDuration: 720 }),
    amber: Object.freeze({ grain: 0.07, grainSize: 1.5, measure: 1, measureDuration: 720, focusSweep: 0.4 }),
    red: Object.freeze({
        contrastPulse: 0.6, contrastDuration: 720,
        flicker: 0.06, idleInterference: 0.9, alertInterference: 3, alertDuration: 220
    }),
    violet: Object.freeze({ depth: 1, depthSpacing: 8, material: 1 })
})

var familyCrt = Object.freeze({
    blue: Object.freeze({ scan: 0.16, pitch: 3, roll: 0.3, rollSpeed: 0.07, rollWidth: 0.22, hsync: 0.7, hsyncRate: 0.12 }),
    green: Object.freeze({ scan: 0.10, pitch: 2, persistence: 0.86 }),
    amber: Object.freeze({ scan: 0.24, pitch: 4, raster: 1, beam: 0.5, beamPeriod: 5,
                           grain: familyEffects.amber.grain, grainSize: familyEffects.amber.grainSize }),
    red: Object.freeze({ scan: 0.08, pitch: 2, hsync: 2, hsyncRate: 0.4,
                         idle: familyEffects.red.idleInterference, flicker: familyEffects.red.flicker }),
    violet: Object.freeze({ mask: 0.26, fringing: 0.9 })
})

function crtValue(family, effect) {
    const values = Object.prototype.hasOwnProperty.call(familyCrt, family) ? familyCrt[family] : null
    return values && Object.prototype.hasOwnProperty.call(values, effect) ? values[effect] : 0
}

var characterRanges = Object.freeze({
    streak: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    streakLength: Object.freeze({ minimum: 6, maximum: 90, step: 1, settingOnly: true }),
    streakSoftness: Object.freeze({ minimum: 1, maximum: 8, step: 0.5, settingOnly: true }),
    edgeRefraction: Object.freeze({ minimum: 0, maximum: 3, step: 0.1 }),
    pulse: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    pulseRate: Object.freeze({ minimum: 0.1, maximum: 1, step: 0.05, settingOnly: true }),
    lock: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    lockDuration: Object.freeze({ minimum: 200, maximum: 1600, step: 20, settingOnly: true }),
    grain: Object.freeze({ minimum: 0, maximum: 0.2, step: 0.01 }),
    grainSize: Object.freeze({ minimum: 1, maximum: 4, step: 0.1, settingOnly: true }),
    measure: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    measureDuration: Object.freeze({ minimum: 200, maximum: 1600, step: 20, settingOnly: true }),
    focusSweep: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    contrastPulse: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    contrastDuration: Object.freeze({ minimum: 200, maximum: 1600, step: 20, settingOnly: true }),
    flicker: Object.freeze({ minimum: 0, maximum: 0.12, step: 0.01 }),
    idleInterference: Object.freeze({ minimum: 0, maximum: 2, step: 0.1 }),
    alertInterference: Object.freeze({ minimum: 0, maximum: 8, step: 0.25 }),
    alertDuration: Object.freeze({ minimum: 100, maximum: 1200, step: 20, settingOnly: true }),
    depth: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 }),
    depthSpacing: Object.freeze({ minimum: 4, maximum: 20, step: 1, settingOnly: true }),
    material: Object.freeze({ minimum: 0, maximum: 1, step: 0.05 })
})

function characterValue(family, parameter) {
    if (parameter === "streak" || parameter === "streakLength" || parameter === "streakSoftness")
        return bloomCharacter(family)[parameter] ?? 0
    const values = Object.prototype.hasOwnProperty.call(familyEffects, family) ? familyEffects[family] : null
    return values && Object.prototype.hasOwnProperty.call(values, parameter) ? values[parameter] : 0
}

function characterRange(family, parameter) {
    if (characterValue(family, parameter) <= 0)
        return null
    return family === "violet" && parameter === "streakLength"
        ? { minimum: 6, maximum: 48, step: 1, settingOnly: true } : characterRanges[parameter]
}

function bounded(value, minimum, maximum, fallback = 0) {
    return Number.isFinite(value) ? Math.min(maximum, Math.max(minimum, value)) : fallback
}

function parallaxOffset(settings) {
    if (!settings?.parallaxEnabled || settings.reducedMotion)
        return Qt.point(0, 0)
    const strength = bounded(settings.parallaxStrength, 0, 12)
    return Qt.point(strength * bounded(settings.parallaxInput.x, -1, 1),
                    strength * bounded(settings.parallaxInput.y, -1, 1))
}

// Reading each position keeps this reactive to ancestor layout moves.
function scenePosition(start) {
    let sceneX = 0
    let sceneY = 0
    for (let item = start; item; item = item.parent) {
        sceneX += item.x
        sceneY += item.y
    }
    return Qt.point(sceneX, sceneY)
}

function firstAvailableFont(candidates) {
    return candidates.find(family => availableFonts.includes(family)) ?? candidates[candidates.length - 1]
}

var defaults = {
    background: "#071014", surface: "#133238", text: "#D8F1ED", disabledBorder: "#3A6A70",
    textSecondary: "#A1B8BB", disabledText: "#7EA6A8", disabledSurface: "#0E1E21",
    fieldSurface: "#0C2126", fieldBorder: "#5E8186",
    switchUncheckedFill: "#E60E1E21", switchUncheckedBorder: "#3A6A70", switchUncheckedThumb: "#7EA6A8",
    success: "#86F0A8", warning: "#F0C56F", error: "#F08A95", info: "#7FA9FF",
    fontFamily: "Segoe UI",
    displayFontFamily: firstAvailableFont(["Rajdhani", "Eurostile Extended", "Bahnschrift", "Segoe UI"]),
    monoFontFamily: firstAvailableFont(["JetBrains Mono", "Cascadia Mono", "Consolas", "Courier New"]),
    fontSize: 12, spacing: 8, radius: 2, minimumTargetSize: 0, motionDuration: 100, progressSweepDuration: 1400
}
var families = {
    blue: {
        accent: "#7FA9FF", focus: "#BFD3FF", readoutText: "#DCEBFF",
        buttonText: "#BFD3FF", buttonPrimaryText: "#DCEBFF", buttonFill: "#0D172C",
        buttonHover: "#263D78", buttonPressed: "#172746", buttonBorder: "#375AB5",
        buttonPrimary: "#3252A5", buttonPrimaryHover: "#3455AC",
        switchCheckedFill: "#E6375AB5", switchCheckedThumb: "#DCEBFF", switchCheckedMark: "#BFD3FF",
        tabFill: "#CC0D172C", tabHover: "#E6172746", tabHoverText: "#BFD3FF",
        tabSelectedFill: "#263D78", tabSelectedText: "#DCEBFF",
        listDivider: "#66263D78", listSelectedFill: "#E6172746",
        panelSurface: "#101F2D", panelBorder: "#375AB5",
        signalBackground: "#0D172C", signalBorder: "#263D78", signalBars: "#4B7BFF"
    },
    green: {
        accent: "#86F0A8", focus: "#C8FFD6", readoutText: "#E0FFF0",
        buttonText: "#C8FFD6", buttonPrimaryText: "#E0FFF0", buttonFill: "#0B2418",
        buttonHover: "#23643E", buttonPressed: "#153E29", buttonBorder: "#32965A",
        buttonPrimary: "#246C40", buttonPrimaryHover: "#256E45",
        switchCheckedFill: "#E632965A", switchCheckedThumb: "#E0FFF0", switchCheckedMark: "#C8FFD6",
        tabFill: "#CC0B2418", tabHover: "#E6153E29", tabHoverText: "#C8FFD6",
        tabSelectedFill: "#23643E", tabSelectedText: "#E0FFF0",
        listDivider: "#6623643E", listSelectedFill: "#E6153E29",
        panelSurface: "#112820", panelBorder: "#32965A",
        signalBackground: "#0B2418", signalBorder: "#23643E", signalBars: "#49D27C"
    },
    amber: {
        accent: "#F0C56F", focus: "#FFE2A8", readoutText: "#FFF2D3",
        buttonText: "#FFE2A8", buttonPrimaryText: "#FFF2D3", buttonFill: "#241B0E",
        buttonHover: "#695025", buttonPressed: "#3F3019", buttonBorder: "#9C7634",
        buttonPrimary: "#745425", buttonPrimaryHover: "#765825",
        switchCheckedFill: "#E69C7634", switchCheckedThumb: "#FFF2D3", switchCheckedMark: "#FFE2A8",
        tabFill: "#CC241B0E", tabHover: "#E63F3019", tabHoverText: "#FFE2A8",
        tabSelectedFill: "#695025", tabSelectedText: "#FFF2D3",
        listDivider: "#66695025", listSelectedFill: "#E63F3019",
        panelSurface: "#2A2114", panelBorder: "#9C7634",
        signalBackground: "#241B0E", signalBorder: "#695025", signalBars: "#D6A44B"
    },
    red: {
        accent: "#F08A95", focus: "#FFD1D6", readoutText: "#FFE5E8",
        buttonText: "#FFD1D6", buttonPrimaryText: "#FFE5E8", buttonFill: "#291217",
        buttonHover: "#70303A", buttonPressed: "#472028", buttonBorder: "#A6414D",
        buttonPrimary: "#973B46", buttonPrimaryHover: "#993C48",
        switchCheckedFill: "#E6A6414D", switchCheckedThumb: "#FFE5E8", switchCheckedMark: "#FFD1D6",
        tabFill: "#CC291217", tabHover: "#E6472028", tabHoverText: "#FFD1D6",
        tabSelectedFill: "#70303A", tabSelectedText: "#FFE5E8",
        listDivider: "#6670303A", listSelectedFill: "#E6472028",
        panelSurface: "#2A1820", panelBorder: "#A6414D",
        signalBackground: "#291217", signalBorder: "#70303A", signalBars: "#D85C69"
    },
    violet: {
        accent: "#A998FF", focus: "#DDD6FF", readoutText: "#EEE9FF",
        buttonText: "#DDD6FF", buttonPrimaryText: "#EEE9FF", buttonFill: "#17132D",
        buttonHover: "#3D3078", buttonPressed: "#28204C", buttonBorder: "#5946AD",
        buttonPrimary: "#5946AD", buttonPrimaryHover: "#5C47B2",
        switchCheckedFill: "#E65946AD", switchCheckedThumb: "#EEE9FF", switchCheckedMark: "#DDD6FF",
        tabFill: "#CC17132D", tabHover: "#E628204C", tabHoverText: "#DDD6FF",
        tabSelectedFill: "#3D3078", tabSelectedText: "#EEE9FF",
        listDivider: "#663D3078", listSelectedFill: "#E628204C",
        panelSurface: "#151F30", panelBorder: "#5946AD",
        signalBackground: "#17132D", signalBorder: "#3D3078", signalBars: "#7A63E8"
    },
    teal: {
        accent: "#7FD7CC", focus: "#BFF0E8", readoutText: "#E0FFFA",
        buttonText: "#BFF0E8", buttonPrimaryText: "#E0FFFA", buttonFill: "#0A2224",
        buttonHover: "#1E5C5A", buttonPressed: "#143A3B", buttonBorder: "#2E8C86",
        buttonPrimary: "#216863", buttonPrimaryHover: "#236A66",
        switchCheckedFill: "#E62E8C86", switchCheckedThumb: "#E0FFFA", switchCheckedMark: "#BFF0E8",
        tabFill: "#CC0A2224", tabHover: "#E6143A3B", tabHoverText: "#BFF0E8",
        tabSelectedFill: "#1E5C5A", tabSelectedText: "#E0FFFA",
        listDivider: "#661E5C5A", listSelectedFill: "#E6143A3B",
        panelSurface: "#102A2D", panelBorder: "#2E8C86",
        signalBackground: "#0A2224", signalBorder: "#1E5C5A", signalBars: "#46BDB0"
    },
    neutral: {
        accent: "#A1B8BB", focus: "#C5D5D8", readoutText: "#E2ECEE",
        buttonText: "#C5D5D8", buttonPrimaryText: "#E2ECEE", buttonFill: "#101F24",
        buttonHover: "#304B52", buttonPressed: "#20343A", buttonBorder: "#48666D",
        buttonPrimary: "#425D63", buttonPrimaryHover: "#465F65",
        switchCheckedFill: "#E648666D", switchCheckedThumb: "#E2ECEE", switchCheckedMark: "#C5D5D8",
        tabFill: "#CC101F24", tabHover: "#E620343A", tabHoverText: "#C5D5D8",
        tabSelectedFill: "#304B52", tabSelectedText: "#E2ECEE",
        listDivider: "#66304B52", listSelectedFill: "#E620343A",
        panelSurface: "#11272D", panelBorder: "#48666D",
        signalBackground: "#101F24", signalBorder: "#304B52", signalBars: "#65848A"
    }
}
function resolve(key, local, application, family) {
    if (local && local[key] !== undefined && local[key] !== null) return local[key]
    if (application && application[key] !== undefined && application[key] !== null) return application[key]
    var palette = Object.prototype.hasOwnProperty.call(families, family) ? families[family] : families.blue
    if (palette[key] !== undefined) return palette[key]
    return defaults[key]
}
