pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// An application or item icon that stays sharp at any scale. Without a usable `source` it draws a generated icon
// from the first letter of `name`, tinted by a colour family derived from the name so the same name always
// gets the same family. `unavailable` greys the icon and adds a slash, so the state does not rely on colour.
Item {
    id: icon

    required property Theme theme
    // Image URL, ideally a vector or high-resolution file. Empty selects the generated icon.
    property url source
    // Name of the item. Provides the accessible name, the letter and the default colour family.
    property string name
    // Colour family of the generated icon; empty derives one from `name`.
    property string family
    property bool unavailable: false

    readonly property var families: ["blue", "green", "amber", "red", "violet"]
    readonly property string resolvedFamily: family.length > 0 ? family : familyFor(name)
    readonly property bool showsImage: image.status === Image.Ready
    readonly property string initial: {
        const trimmed = name.trim()
        return trimmed.length > 0 ? trimmed.charAt(0).toUpperCase() : "?"
    }

    // The same name always yields the same family.
    function familyFor(text) {
        let hash = 0
        for (let i = 0; i < text.length; ++i)
            hash = (hash * 31 + text.charCodeAt(i)) % 1000003
        return families[hash % families.length]
    }

    implicitWidth: 32
    implicitHeight: 32
    Accessible.role: Accessible.Graphic
    Accessible.name: name
    Accessible.description: unavailable ? qsTr("Unavailable") : ""

    Theme {
        id: familyTheme

        family: icon.resolvedFamily
    }

    Image {
        id: image

        anchors.fill: parent
        source: icon.source
        // Render at device resolution so the icon is crisp on high-density screens.
        sourceSize: Qt.size(icon.width * icon.Screen.devicePixelRatio, icon.height * icon.Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        asynchronous: true
        opacity: icon.unavailable ? 0.4 : 1
        Accessible.ignored: true
    }

    Rectangle {
        anchors.fill: parent
        visible: !icon.showsImage
        radius: icon.theme.radius * 2
        color: icon.unavailable ? icon.theme.disabledSurface : familyTheme.buttonFill
        border.width: 1.5
        border.color: icon.unavailable ? icon.theme.disabledBorder : familyTheme.accent
        Accessible.ignored: true

        Text {
            anchors.centerIn: parent
            text: icon.initial
            font.family: icon.theme.displayFontFamily
            font.pixelSize: Math.round(icon.height * 0.5)
            font.bold: true
            color: icon.unavailable ? icon.theme.disabledText : familyTheme.accent
            Accessible.ignored: true
        }
    }

    Shape {
        anchors.fill: parent
        visible: icon.unavailable
        Accessible.ignored: true

        ShapePath {
            fillColor: "transparent"
            strokeColor: icon.theme.textSecondary
            strokeWidth: 2
            capStyle: ShapePath.RoundCap

            startX: icon.width * 0.12
            startY: icon.height * 0.88
            PathLine { x: icon.width * 0.88; y: icon.height * 0.12 }
        }
    }
}
