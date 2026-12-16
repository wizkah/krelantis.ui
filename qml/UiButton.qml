import QtQuick
import QtQuick.Templates as Controls

Controls.Button {
    id: control
    required property Theme theme
    property bool primary: false
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: Math.max(64, label.implicitWidth + 28)
    implicitHeight: 30
    contentItem: Text {
        id: label
        text: control.text
        font.family: control.theme.fontFamily
        font.pixelSize: control.theme.fontSize
        font.weight: Font.DemiBold
        font.letterSpacing: 1.2
        font.capitalization: Font.AllUppercase
        color: !control.enabled ? control.theme.disabledText : control.primary ? control.theme.buttonPrimaryText : control.theme.buttonText
        elide: Text.ElideRight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
    background: Rectangle {
        radius: control.theme.radius
        color: !control.enabled ? control.theme.disabledSurface : control.down ? control.theme.buttonPressed : control.primary ? (control.hovered ? control.theme.buttonPrimaryHover : control.theme.buttonPrimary) : (control.hovered ? control.theme.buttonHover : control.theme.buttonFill)
        border.width: 1
        border.color: !control.enabled ? control.theme.disabledBorder : control.hovered ? control.theme.accent : control.theme.buttonBorder
        FocusRing {
            theme: control.theme
            visible: control.visualFocus
        }
    }
}
