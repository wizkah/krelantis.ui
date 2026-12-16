pragma ComponentBehavior: Bound
import QtQuick
import "Tokens.js" as Tokens

Item {
    id: label

    required property Theme theme
    property real emission: 1
    property real tintMix: 0
    property bool streakAllowed: false
    property alias text: glyph.text
    property alias color: glyph.color
    property alias font: glyph.font
    property alias elide: glyph.elide
    property alias textFormat: glyph.textFormat
    property alias wrapMode: glyph.wrapMode
    property alias horizontalAlignment: glyph.horizontalAlignment
    property alias bloomRenderer: halo.item

    readonly property EffectSettings settings: theme.effects
    readonly property var character: Tokens.bloomCharacter(theme.family)
    readonly property real characterAmount: Tokens.bounded(settings?.characterStrength, 0, 1.5)
    readonly property real bloom: Tokens.bounded(settings?.bloomIntensity, 0, 1.5) * emission
        * (1 + (character.gain - 1) * characterAmount)
    readonly property real radius: Tokens.bounded(settings?.bloomRadius, 2, 24, 8)
        * (1 + (character.radius - 1) * characterAmount)
    readonly property real streak: streakAllowed && settings?.bloomStreakEnabled === true
        ? settings.characterAmount(theme.family, "streak") : 0
    readonly property real streakLength: settings?.characterParameter(theme.family, "streakLength") ?? 0
    readonly property real streakSoftness: settings?.characterParameter(theme.family, "streakSoftness") ?? 0
    // Keep the padding stable as the live radius changes.
    readonly property real padding: 66
    readonly property real streakPadding: Tokens.characterRange(theme.family, "streakLength")?.maximum ?? 0
    readonly property real horizontalPadding: streak > 0 ? Math.max(padding, streakPadding + (streakSoftness ? 29 : 0)) : padding

    implicitWidth: glyph.implicitWidth
    implicitHeight: glyph.implicitHeight

    Text {
        id: glyph

        anchors.fill: parent
        Accessible.ignored: true
    }

    Loader {
        id: halo

        x: -label.horizontalPadding
        y: -label.padding
        width: label.width + 2 * label.horizontalPadding
        height: label.height + 2 * label.padding
        active: label.visible && label.enabled && label.text.length > 0 && label.width > 0 && label.height > 0
            && Window.window?.visible === true && Window.visibility !== Window.Minimized
            && GraphicsInfo.shaderType === GraphicsInfo.RhiShader
            && (label.settings?.profile === EffectSettings.Balanced || label.settings?.profile === EffectSettings.Cinematic)
            && label.settings.bloomEnabled && label.bloom > 0

        sourceComponent: SceneBloom {
            emission: glyph
            captureRect: Qt.rect(-label.horizontalPadding, -label.padding, width, height)
            intensity: label.bloom
            radius: label.radius
            resolution: Tokens.bounded(label.settings.bloomResolution, 0.125, 1, 0.25)
            hardness: label.character.hardness * label.characterAmount
            tint: label.theme.accent
            tintMix: label.tintMix
            streak: label.streak
            streakLength: label.streakLength
            streakSoftness: label.streakSoftness
        }
    }
}
