pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.Slider {
    id: control

    required property Theme theme

    padding: 4
    implicitWidth: horizontal ? 200 : Math.max(28, theme.minimumTargetSize)
    implicitHeight: horizontal ? Math.max(28, theme.minimumTargetSize) : 160
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    snapMode: Controls.Slider.SnapAlways

    background: Item {
        Rectangle {
            id: track

            x: control.leftPadding + (control.availableWidth - width) / 2
            y: control.topPadding + (control.availableHeight - height) / 2
            width: control.horizontal ? Math.max(0, control.availableWidth - (control.handle?.width ?? 0)) : 6
            height: control.horizontal ? 6 : Math.max(0, control.availableHeight - (control.handle?.height ?? 0))
            radius: Math.min(width, height) / 2
            color: control.enabled ? control.theme.fieldSurface : control.theme.disabledSurface
            border.color: control.enabled ? control.theme.fieldBorder : control.theme.disabledBorder

            Rectangle {
                x: control.horizontal && control.mirrored ? track.width - width : 0
                y: control.vertical ? track.height - height : 0
                width: control.horizontal ? control.position * track.width : track.width
                height: control.horizontal ? track.height : control.position * track.height
                radius: track.radius
                color: control.enabled ? control.theme.accent : control.theme.disabledBorder
            }
        }
    }

    handle: Rectangle {
        id: thumb

        x: control.horizontal
           ? control.leftPadding + control.visualPosition * Math.max(0, control.availableWidth - width)
           : control.leftPadding + (control.availableWidth - width) / 2
        y: control.vertical
           ? control.topPadding + control.visualPosition * Math.max(0, control.availableHeight - height)
           : control.topPadding + (control.availableHeight - height) / 2
        implicitWidth: 16
        implicitHeight: 16
        radius: width / 2
        color: {
            if (!control.enabled)
                return control.theme.disabledText
            return control.pressed || control.hovered ? control.theme.accent : control.theme.text
        }
        border.color: control.theme.background

        FocusRing {
            theme: control.theme
            radius: thumb.radius + 3
            visible: control.visualFocus
        }
    }
}
