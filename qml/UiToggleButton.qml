import QtQuick
import QtQuick.Templates as Controls

// A button that stays pressed. The track and thumb show the state without relying on colour.
Controls.Button {
    id: control

    required property Theme theme

    readonly property color labelColor: {
        if (!enabled)
            return theme.disabledText
        return checked ? theme.buttonPrimaryText : theme.buttonText
    }

    checkable: true
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: Math.max(64, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(30, theme.minimumTargetSize)
    horizontalPadding: 10
    spacing: 8

    Accessible.name: text
    Accessible.checkable: true
    Accessible.checked: checked

    contentItem: Item {
        implicitWidth: track.width + control.spacing + label.implicitWidth
        implicitHeight: Math.max(track.height, label.implicitHeight)

        Rectangle {
            id: track

            x: control.mirrored ? parent.width - width : 0
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            height: 16
            radius: height / 2
            color: "transparent"
            border.width: 1
            border.color: control.labelColor

            Rectangle {
                objectName: "thumb"
                x: control.checked === control.mirrored ? 3 : track.width - width - 3
                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: width
                radius: width / 2
                color: control.checked ? control.labelColor : "transparent"
                border.width: 1
                border.color: control.labelColor
            }
        }

        Text {
            id: label

            x: control.mirrored ? 0 : track.width + control.spacing
            width: parent.width - track.width - control.spacing
            anchors.verticalCenter: parent.verticalCenter
            text: control.text
            color: control.labelColor
            font.family: control.theme.fontFamily
            font.pixelSize: control.theme.fontSize
            font.weight: Font.DemiBold
            font.letterSpacing: 1.2
            font.capitalization: Font.AllUppercase
            elide: Text.ElideRight
            Accessible.ignored: true
        }
    }

    background: Rectangle {
        radius: control.theme.radius
        color: {
            if (!control.enabled)
                return control.theme.disabledSurface
            if (control.down)
                return control.theme.buttonPressed
            if (control.checked)
                return control.hovered ? control.theme.buttonPrimaryHover : control.theme.buttonPrimary
            return control.hovered ? control.theme.buttonHover : control.theme.buttonFill
        }
        border.width: 1
        border.color: {
            if (!control.enabled)
                return control.theme.disabledBorder
            return control.checked || control.hovered ? control.theme.accent : control.theme.buttonBorder
        }

        FocusRing {
            theme: control.theme
            visible: control.visualFocus
        }
    }
}
