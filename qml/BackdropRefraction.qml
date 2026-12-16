pragma ComponentBehavior: Bound
import QtQuick

ShaderEffect {
    id: glass
    required property Item backdrop
    required property point captureOrigin
    required property real chamfer
    required property real refractionStrength
    required property real edgeRefraction
    required property real materialFinish
    required property color tint
    required property real blurRadius
    required property real dispersion
    required property point parallax
    required property real transmission
    readonly property real captureMargin: 36
    readonly property vector3d frameGeometry: Qt.vector3d(width, height, chamfer)
    readonly property ShaderEffectSource source: ShaderEffectSource {
        sourceItem: glass.backdrop
        sourceRect: Qt.rect(glass.captureOrigin.x - glass.captureMargin, glass.captureOrigin.y - glass.captureMargin,
                            glass.width + 2 * glass.captureMargin, glass.height + 2 * glass.captureMargin)
        textureSize: Qt.size(Math.min(1024, Math.ceil(sourceRect.width)), Math.min(1024, Math.ceil(sourceRect.height)))
        smooth: true
    }
    fragmentShader: "shaders/dialog-refraction.frag.qsb"
}
