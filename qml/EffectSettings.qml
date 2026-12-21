import QtQuick
import "Tokens.js" as Tokens

QtObject {
    enum Profile { Off, Balanced, Cinematic }
    enum GridMode { GridOff, GridStatic, GridGpu }
    enum GridAlignment { GridGlobal, GridLocal, GridAnchored }
    enum InterferenceMode { InterferenceOff, InterferenceEvent, InterferenceContinuous, InterferenceIndependent }

    property int profile: EffectSettings.Off
    property bool reducedMotion: false
    property bool scanlinesEnabled: true
    property bool rollingBandEnabled: true
    property bool glowEnabled: true
    property bool refractionEnabled: true
    property real scanlineStrength: 0.35
    property real scanlineSpacing: 4
    property real bandSpeed: 0.25
    property real glowIntensity: 0.55
    property int glowResolution: 128
    property real refractionStrength: 0.45

    property int gridMode: EffectSettings.GridOff
    property int gridAlignment: EffectSettings.GridGlobal
    property real gridSpacing: Tokens.grid.spacing
    property real gridMinorOpacity: Tokens.grid.minorOpacity
    property real gridMajorOpacity: Tokens.grid.majorOpacity
    property int gridMajorEvery: Tokens.grid.majorEvery

    property bool ambientEnabled: false
    property bool ambientDynamic: false
    property real ambientIntensity: 0.2
    property bool bloomEnabled: false
    property bool bloomStreakEnabled: true
    property real bloomIntensity: 0.55
    property real bloomRadius: 8
    property real bloomResolution: 0.25
    property bool transparencyEnabled: false
    property real glassBlur: 6
    property bool dispersionEnabled: false
    property real dispersionAmount: 1
    property int interferenceMode: EffectSettings.InterferenceOff
    property bool eventEffectsEnabled: false
    property bool continuousEffectsEnabled: false
    property bool interferenceEnabled: true
    property real interferenceAmount: 0.6
    property bool continuousInterferenceEnabled: interferenceEnabled
    property real continuousInterferenceAmount: interferenceAmount
    property bool scanSweepEnabled: false
    property real scanSweepIntensity: 0.55
    property bool continuousScanSweepEnabled: false
    property real continuousScanSweepIntensity: 0.55
    property bool noiseEnabled: false
    property real noiseAmount: 0.05
    property bool continuousNoiseEnabled: noiseEnabled
    property real continuousNoiseAmount: noiseAmount
    property bool parallaxEnabled: false
    property real parallaxStrength: 4
    property real violetParallaxStrength: Tokens.depthParallax.distance
    property point parallaxInput: Qt.point(0, 0)

    property real characterStrength: profile === EffectSettings.Cinematic ? 1 : 0.8
    property var characterOverrides: ({})
    property var characterParameters: ({})

    property bool crtEnabled: false
    property real crtStrength: profile === EffectSettings.Cinematic ? 1 : 0.8
    property bool panelCrtEnabled: false
    property real panelCrtShare: 1
    property bool crtScanlinesEnabled: true
    property bool crtRollingBandEnabled: true
    property bool crtIdleInterferenceEnabled: true
    property bool crtFlickerEnabled: true
    property bool hsyncEnabled: true
    property bool persistenceEnabled: true
    property real persistenceStrength: 1
    property bool rasterBuildEnabled: true
    property bool scanBeamEnabled: true
    property bool shadowMaskEnabled: true
    property bool colourFringingEnabled: true

    readonly property real availableCrtStrength: profile === EffectSettings.Balanced || profile === EffectSettings.Cinematic
        ? Tokens.bounded(crtStrength, 0, 1.5) : 0
    readonly property real activeCrtStrength: crtEnabled ? availableCrtStrength : 0
    readonly property real activePanelCrtStrength: panelCrtEnabled
        ? availableCrtStrength * Tokens.bounded(panelCrtShare, 0, 2) * 0.5 : 0

    function supportsCrtEffect(family: string, effect: string): bool {
        return Tokens.crtValue(family, effect) > 0
            && ["scan", "roll", "idle", "flicker", "hsync", "persistence", "raster", "beam", "mask", "fringing"].includes(effect)
    }

    function crtAmount(family: string, effect: string): real {
        return scaledCrtAmount(family, effect, activeCrtStrength)
    }

    function scaledCrtAmount(family: string, effect: string, strength: real): real {
        if (strength <= 0 || (reducedMotion && !["scan", "persistence", "mask", "fringing", "grain"].includes(effect)))
            return 0
        const amount = Tokens.crtValue(family, effect)
        switch (effect) {
        case "scan": return crtScanlinesEnabled ? amount * strength : 0
        case "roll": return crtRollingBandEnabled ? amount * strength : 0
        case "idle": return crtIdleInterferenceEnabled ? amount * strength : 0
        case "flicker": return crtFlickerEnabled ? amount * strength : 0
        case "hsync": return hsyncEnabled ? amount * strength : 0
        case "persistence": return persistenceEnabled
            ? Math.pow(amount, 1 / Math.max(0.2, strength)) : 0
        case "raster": return rasterBuildEnabled ? amount * strength : 0
        case "beam": return scanBeamEnabled ? amount * strength : 0
        case "mask": return shadowMaskEnabled ? amount * strength : 0
        case "fringing": return colourFringingEnabled ? amount * strength : 0
        case "grain": return amount * strength
        default: return 0
        }
    }

    function supportsCharacterEffect(family: string, effect: string): bool {
        const range = Tokens.characterRange(family, effect)
        return range !== null && range.settingOnly !== true
    }

    function characterEffectEnabled(family: string, effect: string): bool {
        if (!supportsCharacterEffect(family, effect))
            return false
        const override = characterOverrides?.[family]?.[effect]
        return typeof override === "boolean" ? override
            : ["streak", "flicker", "idleInterference", "alertInterference"].includes(effect)
    }

    function setCharacterEffectEnabled(family: string, effect: string, enabled: bool): void {
        if (!supportsCharacterEffect(family, effect) || characterEffectEnabled(family, effect) === enabled)
            return
        const updated = Object.assign({}, characterOverrides)
        const familyOverrides = Object.assign({}, updated[family])
        familyOverrides[effect] = enabled
        updated[family] = familyOverrides
        characterOverrides = updated
    }

    function characterAmount(family: string, effect: string): real {
        if (profile !== EffectSettings.Balanced && profile !== EffectSettings.Cinematic)
            return 0
        return characterEffectEnabled(family, effect)
            ? characterParameter(family, effect) * Tokens.bounded(characterStrength, 0, 1.5) : 0
    }

    function characterParameterRange(family: string, parameter: string): var {
        return Tokens.characterRange(family, parameter)
    }

    function characterParameter(family: string, parameter: string): real {
        const range = characterParameterRange(family, parameter)
        if (!range)
            return 0
        return Tokens.bounded(characterParameters?.[family]?.[parameter], range.minimum, range.maximum,
                              Tokens.characterValue(family, parameter))
    }

    function setCharacterParameter(family: string, parameter: string, value: real): void {
        const range = characterParameterRange(family, parameter)
        if (!range || !Number.isFinite(value))
            return
        const boundedValue = Tokens.bounded(value, range.minimum, range.maximum)
        if (boundedValue === characterParameter(family, parameter))
            return
        const updated = Object.assign({}, characterParameters)
        const familyParameters = Object.assign({}, updated[family])
        familyParameters[parameter] = boundedValue
        updated[family] = familyParameters
        characterParameters = updated
    }

    function resetGrid(): void {
        gridAlignment = EffectSettings.GridGlobal
        gridSpacing = Tokens.grid.spacing
        gridMinorOpacity = Tokens.grid.minorOpacity
        gridMajorOpacity = Tokens.grid.majorOpacity
        gridMajorEvery = Tokens.grid.majorEvery
    }
}
