import QtQuick

QtObject {
    id: phase

    required property bool running
    readonly property real time: running ? CrtTimeline.time : 0
    property bool subscribed: false

    function syncSubscription(): void {
        if (subscribed === running)
            return
        CrtTimeline.clients += running ? 1 : -1
        subscribed = running
    }

    onRunningChanged: syncSubscription()
    Component.onCompleted: syncSubscription()
    Component.onDestruction: {
        if (phase.subscribed)
            --CrtTimeline.clients
    }
}
