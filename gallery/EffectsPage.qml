pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    id: page

    enum Page { Signal, Grid, Lighting, Character, Crt }

    required property Ui.Theme theme
    required property Item backdropSource
    required property Item scenery
    readonly property Ui.EffectSettings settings: theme.effects
    readonly property var selection: sections.model[sections.currentIndex]
    readonly property bool showingCharacter: visible && selection?.page === EffectsPage.Character
    readonly property bool showingCrt: visible && selection?.page === EffectsPage.Crt

    spacing: theme.spacing

    function applyProfile(profile: int): void {
        if (profile !== Ui.EffectSettings.Off) {
            const cinematic = profile === Ui.EffectSettings.Cinematic
            settings.bloomIntensity = cinematic ? 0.9 : 0.55
            settings.bloomRadius = cinematic ? 14 : 8
            settings.bloomResolution = cinematic ? 0.5 : 0.25
            settings.bloomStreakEnabled = true
            settings.bloomEnabled = true
            if (cinematic)
                applyCinematic()
        }
        settings.profile = profile
    }

    function applyCinematic(): void {
        settings.gridMode = Ui.EffectSettings.GridGpu
        settings.interferenceMode = Ui.EffectSettings.InterferenceIndependent
        settings.eventEffectsEnabled = true
        settings.continuousEffectsEnabled = true
        settings.interferenceEnabled = true
        settings.interferenceAmount = 0.8
        settings.noiseEnabled = false
        settings.noiseAmount = 0.05
        settings.scanSweepIntensity = 0.55
        settings.continuousInterferenceEnabled = false
        settings.continuousInterferenceAmount = 0.2
        settings.continuousNoiseEnabled = true
        settings.continuousNoiseAmount = 0.035
        settings.continuousScanSweepEnabled = false
        settings.continuousScanSweepIntensity = 0.55

        for (const key of ["scanlinesEnabled", "rollingBandEnabled", "glowEnabled", "refractionEnabled",
                           "ambientEnabled", "ambientDynamic", "transparencyEnabled", "dispersionEnabled",
                           "parallaxEnabled", "scanSweepEnabled", "crtEnabled", "panelCrtEnabled",
                           "crtScanlinesEnabled", "crtRollingBandEnabled", "crtIdleInterferenceEnabled",
                           "crtFlickerEnabled", "hsyncEnabled", "persistenceEnabled", "rasterBuildEnabled",
                           "scanBeamEnabled", "shadowMaskEnabled", "colourFringingEnabled"]) {
            settings[key] = true
        }

        for (const [family, effects] of [
            ["blue", ["streak", "edgeRefraction"]],
            ["green", ["pulse", "lock"]],
            ["amber", ["grain", "measure", "focusSweep"]],
            ["red", ["contrastPulse", "flicker", "idleInterference", "alertInterference"]],
            ["violet", ["streak", "depth", "material"]]
        ]) {
            for (const effect of effects)
                settings.setCharacterEffectEnabled(family, effect, true)
        }
    }

    Ui.UiTabBar {
        id: sections

        Layout.fillWidth: true
        theme: page.theme
        Accessible.name: qsTr("Effects sections")
        model: [
            { label: qsTr("Signal"), page: EffectsPage.Signal },
            { label: qsTr("Grid"), page: EffectsPage.Grid },
            { label: qsTr("Light"), page: EffectsPage.Lighting, section: LightingSamples.Light },
            { label: qsTr("Glass"), page: EffectsPage.Lighting, section: LightingSamples.Glass },
            { label: qsTr("Interference"), page: EffectsPage.Lighting, section: LightingSamples.Interference },
            { label: qsTr("Character"), page: EffectsPage.Character },
            { label: qsTr("CRT"), page: EffectsPage.Crt }
        ]
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 2 * page.theme.spacing

        Ui.UiTabBar {
            theme: page.theme
            Accessible.name: qsTr("Effect profile")
            model: [qsTr("Effects off"), qsTr("Balanced"), qsTr("Cinematic")]
            currentIndex: page.settings.profile
            onCurrentIndexChanged: {
                if (currentIndex >= 0 && currentIndex !== page.settings.profile)
                    page.applyProfile(currentIndex)
            }
        }

        Ui.UiSwitch {
            theme: page.theme
            text: qsTr("Reduced motion")
            checked: page.settings.reducedMotion
            onToggled: page.settings.reducedMotion = checked
        }
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        EffectSamples {
            width: parent.width
            visible: page.selection?.page === EffectsPage.Signal
            theme: page.theme
            backdropSource: page.scenery
            dialogBackdrop: page.backdropSource
        }

        GridSamples {
            width: parent.width
            visible: page.selection?.page === EffectsPage.Grid
            theme: page.theme
            scenery: page.scenery
        }

        LightingSamples {
            width: parent.width
            visible: page.selection?.page === EffectsPage.Lighting
            theme: page.theme
            scenery: page.scenery
            section: page.selection?.section ?? -1
        }

        CharacterSamples {
            width: parent.width
            visible: page.showingCharacter
            theme: page.theme
            scenery: page.scenery
        }

        CrtSamples {
            width: parent.width
            visible: page.showingCrt
            theme: page.theme
        }
    }
}
