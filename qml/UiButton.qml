pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.Button {
    id: control
    required property Theme theme
    property bool primary: false
    // Name from UiSymbol, or path data on its 24 x 24 grid for a symbol of the host. `display` places it.
    property string symbol
    property string symbolPath
    // Cuts the top left and bottom right corners to match UiPanel.
    property bool chamfered: false
    readonly property color fillColor: !enabled ? theme.disabledSurface : down ? theme.buttonPressed : primary ? (hovered ? theme.buttonPrimaryHover : theme.buttonPrimary) : (hovered ? theme.buttonHover : theme.buttonFill)
    readonly property color outlineColor: !enabled ? theme.disabledBorder : hovered ? theme.accent : theme.buttonBorder
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    implicitWidth: label.symbolOnly ? implicitHeight : Math.max(64, label.implicitWidth + 28)
    implicitHeight: Math.max(30, theme.minimumTargetSize, label.stacked ? label.implicitHeight + 10 : 0)
    Accessible.name: text
    contentItem: SymbolLabel {
        id: label
        theme: control.theme
        label: control.text
        symbol: control.symbol
        symbolPath: control.symbolPath
        display: control.display
        mirrored: control.mirrored
        color: !control.enabled ? control.theme.disabledText : control.primary ? control.theme.buttonPrimaryText : control.theme.buttonText
        horizontalAlignment: Text.AlignHCenter
    }
    background: Rectangle {
        radius: control.theme.radius
        color: control.chamfered ? "transparent" : control.fillColor
        border.width: control.chamfered ? 0 : 1
        border.color: control.outlineColor
        Loader {
            anchors.fill: parent
            active: control.chamfered
            sourceComponent: ChamferFrame {
                fillColor: control.fillColor
                outlineColor: control.outlineColor
            }
        }
        FocusRing {
            theme: control.theme
            visible: control.visualFocus
        }
    }
}
