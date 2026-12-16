pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.ProgressBar {
    id: control

    required property Theme theme
    property bool reducedMotion: theme.effects?.reducedMotion ?? false

    padding: 2
    implicitWidth: 200
    implicitHeight: 12
    focusPolicy: Qt.NoFocus
    Accessible.description: indeterminate ? qsTr("In progress") : ""

    background: Rectangle {
        radius: control.theme.radius
        color: control.enabled ? control.theme.fieldSurface : control.theme.disabledSurface
        border.color: control.enabled ? control.theme.fieldBorder : control.theme.disabledBorder
    }

    contentItem: Item {
        id: track
        clip: true

        Rectangle {
            id: fill
            readonly property real segmentFraction: 0.28
            property real sweepPosition: 0

            x: {
                if (!control.indeterminate)
                    return control.mirrored ? track.width - width : 0
                if (!sweep.running)
                    return (track.width - width) / 2
                return control.mirrored ? track.width - width - sweepPosition * track.width
                                        : sweepPosition * track.width
            }
            width: track.width * (control.indeterminate ? segmentFraction : control.position)
            height: track.height
            radius: Math.min(control.theme.radius, width / 2)
            color: control.enabled ? control.theme.accent : control.theme.disabledText
        }

        NumberAnimation {
            id: sweep
            target: fill
            property: "sweepPosition"
            from: -fill.segmentFraction
            to: 1
            duration: Math.min(2147483647, control.theme.progressSweepDuration * (control.reducedMotion ? 2 : 1))
            loops: Animation.Infinite
            running: control.indeterminate && control.enabled
                     && control.visible && control.Window.window?.visible === true
                     && control.Window.visibility !== Window.Minimized
        }
    }
}
