pragma Singleton
import QtQuick

QtObject {
    id: timeline

    property real time: 0
    property int clients: 0

    readonly property FrameAnimation driver: FrameAnimation {
        running: timeline.clients > 0
        onTriggered: timeline.time += Math.min(frameTime, 0.05)
    }
}
