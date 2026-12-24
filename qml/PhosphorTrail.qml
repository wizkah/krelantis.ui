pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: trail

    required property Item target
    required property real decay
    property real intensity: 1
    property bool updating: false
    // The buffer that holds the newest frame; the other one is written next.
    property int front: 0

    function step(): void {
        const back = 1 - front
        currentFrame.scheduleUpdate()
        buffers.itemAt(back).scheduleUpdate()
        front = back
    }

    // A restarted afterglow timer turns updating off and on again within one event; only a real stop counts.
    function settle(): void {
        if (!updating)
            step()
    }

    onUpdatingChanged: {
        if (!updating)
            Qt.callLater(settle)
    }
    Component.onCompleted: step()

    ShaderEffectSource {
        id: currentFrame

        sourceItem: trail.target
        live: trail.updating
        visible: false
    }

    // Two buffers take turns instead of one recursive source: Qt 6.8 never hands a recursive
    // source its previous frame when the window is multisampled.
    Repeater {
        id: buffers

        model: 2

        ShaderEffectSource {
            id: buffer

            required property int index

            anchors.fill: parent
            sourceItem: accumulation
            hideSource: true
            live: false
            visible: false

            ShaderEffect {
                id: accumulation

                width: buffer.width
                height: buffer.height
                readonly property ShaderEffectSource current: currentFrame
                readonly property Item previous: buffers.count === 2 ? buffers.itemAt(1 - buffer.index) : null
                // The configured decay is the retained fraction for one frame at 60 Hz.
                readonly property real decay: trail.updating ? Math.pow(trail.decay, clock.frameTime * 60) : 0
                fragmentShader: "shaders/phosphor-trail.frag.qsb"
            }
        }
    }

    ShaderEffect {
        anchors.fill: parent
        readonly property Item source: buffers.count === 2 ? buffers.itemAt(trail.front) : null
        opacity: 0.75 * trail.intensity
    }

    FrameAnimation {
        id: clock

        running: trail.updating
        onTriggered: trail.step()
    }
}
