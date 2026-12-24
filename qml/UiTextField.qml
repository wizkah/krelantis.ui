import QtQuick
import QtQuick.Templates as Controls

Controls.TextField {
    id: control

    required property Theme theme
    property string errorText: ""

    implicitWidth: implicitBackgroundWidth + leftInset + rightInset
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)
    padding: theme.spacing
    leftPadding: padding + (LayoutMirroring.enabled && errorMark.visible ? errorMark.implicitWidth + padding : 0)
    rightPadding: padding + (!LayoutMirroring.enabled && errorMark.visible ? errorMark.implicitWidth + padding : 0)
    hoverEnabled: true
    selectByMouse: true
    verticalAlignment: TextInput.AlignVCenter
    color: enabled ? theme.text : theme.disabledText
    placeholderTextColor: enabled ? theme.textSecondary : theme.disabledText
    selectionColor: theme.accent
    selectedTextColor: theme.background
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize

    Accessible.role: Accessible.EditableText
    Accessible.description: errorText

    Text {
        x: control.leftPadding
        y: control.topPadding
        width: Math.max(0, control.width - control.leftPadding - control.rightPadding)
        height: Math.max(0, control.height - control.topPadding - control.bottomPadding)
        text: control.placeholderText
        color: control.placeholderTextColor
        font: control.font
        horizontalAlignment: control.effectiveHorizontalAlignment
        verticalAlignment: control.verticalAlignment
        renderType: control.renderType
        elide: Text.ElideRight
        visible: control.length === 0 && control.preeditText.length === 0
                 && (!control.activeFocus || control.effectiveHorizontalAlignment !== TextInput.AlignHCenter)
        Accessible.ignored: true
    }

    Text {
        id: errorMark
        x: control.LayoutMirroring.enabled ? control.padding : control.width - control.padding - width
        anchors.verticalCenter: parent.verticalCenter
        text: "!"
        color: control.theme.error
        font.family: control.font.family
        font.pixelSize: control.font.pixelSize
        font.bold: true
        visible: control.enabled && control.errorText.length > 0
        Accessible.ignored: true
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: Math.max(34, control.theme.minimumTargetSize)
        radius: control.theme.radius
        color: control.enabled ? control.theme.fieldSurface : control.theme.disabledSurface
        border.width: 1
        border.color: {
            if (!control.enabled)
                return control.theme.disabledBorder
            if (errorMark.visible)
                return control.theme.error
            return control.hovered ? control.theme.accent : control.theme.fieldBorder
        }

        FocusRing {
            theme: control.theme
            visible: control.enabled && control.activeFocus
        }
    }
}
