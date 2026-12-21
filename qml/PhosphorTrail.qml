pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: trail

    required property Item target
    required property real decay
    property real intensity: 1
    property bool updating: false

    onUpdatingChanged: {
        if (!updating) {
            currentFrame.scheduleUpdate()
            feedback.scheduleUpdate()
        }
    }

    ShaderEffectSource {
        id: currentFrame

        sourceItem: trail.target
        live: trail.updating
        visible: false
    }

    ShaderEffect {
        id: accumulation

        anchors.fill: parent
        readonly property ShaderEffectSource current: currentFrame
        readonly property ShaderEffectSource previous: feedback
        // The configured decay is the retained fraction for one frame at 60 Hz.
        readonly property real decay: trail.updating ? Math.pow(trail.decay, clock.frameTime * 60) : 0
        fragmentShader: "shaders/phosphor-trail.frag.qsb"
    }

    ShaderEffectSource {
        id: feedback

        anchors.fill: parent
        sourceItem: accumulation
        hideSource: true
        recursive: true
        live: trail.updating
        opacity: 0.75 * trail.intensity
    }

    FrameAnimation {
        id: clock

        running: trail.updating
        // The recursive source needs a frame even after the input stops changing.
        onTriggered: feedback.scheduleUpdate()
    }
}
