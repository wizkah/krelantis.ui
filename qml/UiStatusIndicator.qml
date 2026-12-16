pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

RowLayout {
    id: indicator

    enum Status { Info, Success, Warning, Error }

    required property Theme theme
    required property string text
    property int status: UiStatusIndicator.Info

    spacing: theme.spacing
    Accessible.role: Accessible.StaticText
    Accessible.name: text
    Accessible.description: marker.appearance.description

    Rectangle {
        Layout.alignment: Qt.AlignTop
        implicitWidth: Math.max(14, indicator.theme.fontSize + 8)
        implicitHeight: implicitWidth
        radius: width / 2
        color: "transparent"
        border.color: marker.color
        Accessible.ignored: true

        Shape {
            id: marker

            readonly property var appearance: {
                switch (indicator.status) {
                case UiStatusIndicator.Success:
                    return { path: "M 2 6.5 L 5 9.5 L 10 2.5", color: indicator.theme.success, description: qsTr("Success") }
                case UiStatusIndicator.Warning:
                    return { path: "M 6 3 L 6 6.5 M 6 9 L 6 9.1", color: indicator.theme.warning, description: qsTr("Warning") }
                case UiStatusIndicator.Error:
                    return { path: "M 3 3 L 9 9 M 3 9 L 9 3", color: indicator.theme.error, description: qsTr("Error") }
                default:
                    return { path: "M 6 3 L 6 3.1 M 6 5.5 L 6 9", color: indicator.theme.info, description: qsTr("Information") }
                }
            }
            readonly property color color: indicator.enabled ? appearance.color : indicator.theme.disabledText

            anchors.centerIn: parent
            width: 12
            height: 12
            scale: (parent.width - 8) / width
            Accessible.ignored: true

            ShapePath {
                fillColor: "transparent"
                strokeColor: marker.color
                strokeWidth: 1.5
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                PathSvg { path: marker.appearance.path }
            }
        }
    }

    Text {
        Layout.fillWidth: true
        text: indicator.text
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: indicator.enabled ? indicator.theme.text : indicator.theme.disabledText
        font.family: indicator.theme.fontFamily
        font.pixelSize: indicator.theme.fontSize
        Accessible.ignored: true
    }
}
