import QtQuick
import QtQuick.Templates as Controls

Controls.Switch {
    id: control

    required property Theme theme

    implicitWidth: Math.max(implicitIndicatorWidth + 2 * padding,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(26, theme.minimumTargetSize, implicitIndicatorHeight + topPadding + bottomPadding,
                             implicitContentHeight + topPadding + bottomPadding)
    padding: 2
    spacing: theme.spacing
    leftPadding: padding + (text.length > 0 && !mirrored ? implicitIndicatorWidth + spacing : 0)
    rightPadding: padding + (text.length > 0 && mirrored ? implicitIndicatorWidth + spacing : 0)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize + 1

    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked

    contentItem: Text {
        text: control.text
        font: control.font
        color: control.enabled ? control.theme.text : control.theme.disabledText
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    indicator: Rectangle {
        id: track

        readonly property real thumbInset: 2
        readonly property real thumbTravel: width - thumb.width - 2 * thumbInset

        x: {
            if (control.text.length === 0)
                return (control.width - width) / 2
            return control.mirrored ? control.width - control.padding - width : control.padding
        }
        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: 34
        implicitHeight: 16
        radius: height / 2
        color: {
            if (!control.enabled)
                return control.theme.disabledSurface
            return control.checked ? control.theme.switchCheckedFill : control.theme.switchUncheckedFill
        }
        border.width: 1
        border.color: {
            if (!control.enabled)
                return control.theme.disabledBorder
            return control.checked ? control.theme.accent : control.theme.switchUncheckedBorder
        }

        Rectangle {
            readonly property color markColor: {
                if (!control.enabled)
                    return control.theme.disabledText
                return control.checked ? control.theme.switchCheckedMark : control.theme.switchUncheckedThumb
            }

            x: track.thumbInset + (thumb.width - width) / 2
               + (control.checked === control.mirrored ? track.thumbTravel : 0)
            anchors.verticalCenter: parent.verticalCenter
            width: control.checked ? 2 : 6
            height: 8
            radius: control.checked ? 0 : width / 2
            color: control.checked ? markColor : "transparent"
            border.width: control.checked ? 0 : 1
            border.color: markColor
            Accessible.ignored: true
        }

        Rectangle {
            id: thumb

            x: track.thumbInset + control.visualPosition * track.thumbTravel
            anchors.verticalCenter: parent.verticalCenter
            width: 12
            height: width
            radius: width / 2
            color: {
                if (!control.enabled)
                    return control.theme.disabledText
                if (control.checked)
                    return control.theme.switchCheckedThumb
                return control.down ? control.theme.text : control.theme.switchUncheckedThumb
            }
        }

        FocusRing {
            theme: control.theme
            radius: track.radius + 3
            visible: control.visualFocus
        }
    }
}
