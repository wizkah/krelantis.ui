pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: bloom

    required property Item emission
    required property real intensity
    required property real radius
    required property real resolution
    property rect captureRect: Qt.rect(0, 0, emission.width, emission.height)
    property color tint: "white"
    property real tintMix: 0
    property real hardness: 0
    property real streak: 0
    property real streakLength: 0
    property real streakSoftness: 0

    readonly property size targetSize: Qt.size(Math.min(2048, Math.max(8, Math.ceil(width * resolution))),
                                              Math.min(2048, Math.max(8, Math.ceil(height * resolution))))

    ShaderEffectSource {
        id: emissionMask

        sourceItem: bloom.emission
        sourceRect: bloom.captureRect
        textureSize: bloom.targetSize
        smooth: true
        visible: false
    }

    ShaderEffect {
        id: horizontal

        anchors.fill: parent
        readonly property ShaderEffectSource source: emissionMask
        readonly property point offset: Qt.point(bloom.radius / Math.max(1, width), 0)
        readonly property real gain: 1
        readonly property bool additive: false
        readonly property color tint: bloom.tint
        readonly property real tintMix: 0
        readonly property real hardness: 0
        vertexShader: "shaders/effect.vert.qsb"
        fragmentShader: "shaders/bloom-blur.frag.qsb"
    }

    ShaderEffectSource {
        id: horizontalTexture

        sourceItem: horizontal
        hideSource: true
        textureSize: bloom.targetSize
        smooth: true
        visible: false
    }

    ShaderEffect {
        anchors.fill: parent
        readonly property ShaderEffectSource source: horizontalTexture
        readonly property point offset: Qt.point(0, bloom.radius / (3 * Math.max(1, height)))
        readonly property real gain: bloom.intensity
        readonly property bool additive: true
        readonly property color tint: bloom.tint
        readonly property real tintMix: bloom.tintMix
        readonly property real hardness: bloom.hardness
        vertexShader: "shaders/effect.vert.qsb"
        fragmentShader: "shaders/bloom-blur.frag.qsb"
    }

    Loader {
        anchors.fill: parent
        active: bloom.streak > 0 && bloom.streakLength > 1

        sourceComponent: ShaderEffect {
            readonly property ShaderEffectSource source: bloom.streakSoftness > 0 ? horizontalTexture : emissionMask
            readonly property real tapStep: bloom.streakLength / (20 * Math.max(1, width))
            readonly property real softness: bloom.streakSoftness / Math.max(1, height)
            readonly property real gain: bloom.streak * bloom.intensity * 2
            readonly property color tint: bloom.tint
            readonly property real tintMix: bloom.streakSoftness > 0 ? Math.max(0.65, bloom.tintMix) : bloom.tintMix
            vertexShader: "shaders/effect.vert.qsb"
            fragmentShader: "shaders/bloom-streak.frag.qsb"
        }
    }
}
