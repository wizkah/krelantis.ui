pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.ComboBox {
    id: control

    required property Theme theme
    property string placeholderText: qsTr("Choose an option")

    implicitWidth: implicitBackgroundWidth
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding)
    padding: theme.spacing
    spacing: theme.spacing
    leftPadding: padding + (mirrored ? implicitIndicatorWidth + spacing : 0)
    rightPadding: padding + (mirrored ? 0 : implicitIndicatorWidth + spacing)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize

    contentItem: Text {
        text: control.currentIndex < 0 && !control.displayText ? control.placeholderText : control.displayText
        font: control.font
        color: {
            if (!control.enabled)
                return control.theme.disabledText
            return control.currentIndex < 0 ? control.theme.textSecondary : control.theme.text
        }
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    indicator: Text {
        x: control.mirrored ? control.padding : control.width - control.padding - width
        anchors.verticalCenter: parent.verticalCenter
        text: control.popup.visible ? "▴" : "▾"
        font.family: control.font.family
        font.pixelSize: control.font.pixelSize + 2
        color: control.enabled ? control.theme.text : control.theme.disabledText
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
            return control.hovered || control.down ? control.theme.accent : control.theme.fieldBorder
        }

        FocusRing {
            theme: control.theme
            visible: control.enabled && (control.visualFocus || control.popup.visible)
        }
    }

    delegate: Controls.ItemDelegate {
        id: option

        required property int index
        required property var model

        width: ListView.view.width
        implicitHeight: Math.max(30, control.theme.minimumTargetSize, implicitContentHeight + topPadding + bottomPadding)
        padding: control.theme.spacing
        text: option.model[control.textRole]
        font: control.font
        highlighted: control.highlightedIndex === index
        Accessible.selected: control.currentIndex === index

        contentItem: Text {
            text: option.text
            font: option.font
            color: option.highlighted ? control.theme.background : control.theme.text
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            Accessible.ignored: true
        }

        background: Rectangle {
            color: option.highlighted ? control.theme.accent : control.theme.surface

            Rectangle {
                x: option.mirrored ? parent.width - width : 0
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: parent.height / 2
                color: option.highlighted ? control.theme.background : control.theme.accent
                visible: option.Accessible.selected
            }
        }
    }

    popup: Controls.Popup {
        id: menu

        y: control.height + 4
        width: control.width
        implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
        height: Math.min(implicitHeight, Math.max(0, control.Window.height - topMargin - bottomMargin))
        padding: 1
        margins: 6

        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: control.delegateModel
            currentIndex: control.highlightedIndex
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds

            Controls.ScrollIndicator.vertical: Controls.ScrollIndicator {
                id: scrollIndicator

                implicitWidth: 3
                contentItem: Rectangle {
                    color: control.theme.textSecondary
                    visible: scrollIndicator.size < 1
                }
            }
        }

        background: Rectangle {
            color: control.theme.surface
            border.color: control.theme.fieldBorder
            radius: control.theme.radius
        }
    }
}
