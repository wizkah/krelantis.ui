pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// A compact presence marker for icons and list rows. The shape carries the state so that colour is never the
// only cue: a filled disc is active, a half-filled ring is standby and an empty ring is inactive.
Item {
    id: led

    enum State { Inactive, Standby, Active }

    required property Theme theme
    property int state: UiStatusLed.Inactive
    // Accessible name of the marked item, for example the application's name.
    property string text

    readonly property string stateDescription: {
        switch (state) {
        case UiStatusLed.Active:
            return qsTr("Active")
        case UiStatusLed.Standby:
            return qsTr("Standby")
        default:
            return qsTr("Inactive")
        }
    }
    readonly property color markColor: {
        if (!enabled)
            return theme.disabledText
        switch (state) {
        case UiStatusLed.Active:
            return theme.success
        case UiStatusLed.Standby:
            return theme.warning
        default:
            return theme.textSecondary
        }
    }

    implicitWidth: Math.max(10, theme.fontSize - 2)
    implicitHeight: implicitWidth
    Accessible.role: Accessible.StaticText
    Accessible.name: text
    Accessible.description: stateDescription

    Shape {
        width: 12
        height: 12
        scale: led.width / width
        transformOrigin: Item.TopLeft
        Accessible.ignored: true

        ShapePath {
            fillColor: led.state === UiStatusLed.Active ? led.markColor : "transparent"
            strokeColor: led.markColor
            strokeWidth: 1.5
            capStyle: ShapePath.RoundCap

            PathSvg { path: "M 6 1.5 A 4.5 4.5 0 1 1 6 10.5 A 4.5 4.5 0 1 1 6 1.5 Z" }
        }

        ShapePath {
            fillColor: led.state === UiStatusLed.Standby ? led.markColor : "transparent"
            strokeColor: "transparent"

            PathSvg { path: "M 6 1.5 A 4.5 4.5 0 0 0 6 10.5 Z" }
        }
    }
}
