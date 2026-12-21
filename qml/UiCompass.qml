pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

// Heading-up compass: the ring turns under a fixed index, the middle shows the heading.
Item {
    id: compass

    required property Theme theme
    required property real heading          // degrees, 0 = north, 90 = east
    property real bearing: NaN              // optional target direction in degrees
    property bool reducedMotion: theme.effects?.reducedMotion ?? false

    readonly property real degrees: normalized(heading)
    readonly property bool hasBearing: Number.isFinite(bearing)
    // Eight wind names clockwise from north; hosts set them in their own language.
    property var windNames: [qsTr("N"), qsTr("NE"), qsTr("E"), qsTr("SE"), qsTr("S"), qsTr("SW"), qsTr("W"), qsTr("NW")]
    readonly property string wind: windNames[Math.round(degrees / 45) % 8]
    readonly property string headingText: threeDigits(degrees)

    readonly property real centre: Math.min(width, height) / 2
    readonly property real radius: Math.max(20, centre - 14)

    implicitWidth: 200
    implicitHeight: 200
    Accessible.role: Accessible.Indicator
    Accessible.name: qsTr("Compass")
    Accessible.description: hasBearing
        ? qsTr("Heading %1° %2, target %3°").arg(headingText).arg(wind).arg(threeDigits(normalized(bearing)))
        : qsTr("Heading %1° %2").arg(headingText).arg(wind)

    function normalized(angle: real): real {
        return Number.isFinite(angle) ? (angle % 360 + 360) % 360 : 0
    }

    function threeDigits(angle: real): string {
        return String(Math.round(angle) % 360).padStart(3, "0")
    }

    function pointAt(angle: real, distance: real): point {
        const radians = angle * Math.PI / 180
        return Qt.point(radius + Math.sin(radians) * distance, radius - Math.cos(radians) * distance)
    }

    function ticks(step: int, skip: int, length: real): var {
        const result = []
        for (let angle = 0; angle < 360; angle += step) {
            if (skip === 0 || angle % skip !== 0)
                result.push([pointAt(angle, radius), pointAt(angle, radius - length)])
        }
        return result
    }

    InstrumentFrame {
        anchors.centerIn: parent
        width: compass.centre * 2
        height: width
        theme: compass.theme
        persistenceKey: compass.degrees

        Item {
            id: dial
            anchors.centerIn: parent
            width: compass.radius * 2
            height: width

            // Static inner ring and cross hairs.
            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Qt.alpha(compass.theme.signalBars, 0.45)
                    strokeWidth: 1
                    fillColor: "transparent"
                    PathAngleArc {
                        centerX: compass.radius; centerY: compass.radius
                        radiusX: compass.radius * 0.5; radiusY: radiusX
                        sweepAngle: 360
                    }
                }
                ShapePath {
                    strokeColor: Qt.alpha(compass.theme.signalBars, 0.45)
                    strokeWidth: 1
                    fillColor: "transparent"
                    PathMultiline {
                        paths: [0, 90, 180, 270].map(angle => [compass.pointAt(angle, compass.radius * 0.5),
                                                              compass.pointAt(angle, compass.radius * 0.62)])
                    }
                }
            }

            Item {
                id: rose
                anchors.fill: parent
                rotation: -compass.degrees

                Behavior on rotation {
                    enabled: !compass.reducedMotion
                    RotationAnimation { direction: RotationAnimation.Shortest; duration: 220 }
                }

                Shape {
                    anchors.fill: parent
                    preferredRendererType: Shape.CurveRenderer

                    ShapePath {
                        strokeColor: compass.theme.signalBars
                        strokeWidth: 1
                        fillColor: "transparent"
                        PathAngleArc {
                            centerX: compass.radius; centerY: compass.radius
                            radiusX: compass.radius; radiusY: compass.radius
                            sweepAngle: 360
                        }
                    }
                    ShapePath {
                        strokeColor: Qt.alpha(compass.theme.accent, 0.6)
                        strokeWidth: 1
                        fillColor: "transparent"
                        PathMultiline { paths: compass.ticks(5, 30, 5) }
                    }
                    ShapePath {
                        strokeColor: compass.enabled ? compass.theme.accent : compass.theme.disabledText
                        strokeWidth: 2
                        fillColor: "transparent"
                        PathMultiline { paths: compass.ticks(30, 0, 10) }
                    }
                    // North is a filled triangle, recognisable without colour.
                    ShapePath {
                        strokeColor: "transparent"
                        fillColor: compass.theme.readoutText
                        PathPolyline {
                            path: [compass.pointAt(0, compass.radius + 1), compass.pointAt(-6, compass.radius - 13),
                                   compass.pointAt(6, compass.radius - 13), compass.pointAt(0, compass.radius + 1)]
                        }
                    }
                }

                Repeater {
                    model: 4

                    Text {
                        required property int index
                        readonly property point place: compass.pointAt(index * 90, compass.radius - 24)

                        x: place.x - width / 2
                        y: place.y - height / 2
                        // Letters stay upright while the ring turns.
                        rotation: -rose.rotation
                        visible: compass.radius > 50
                        text: compass.windNames[index * 2]
                        color: index === 0 ? compass.theme.readoutText : compass.theme.textSecondary
                        font.family: compass.theme.displayFontFamily
                        font.pixelSize: compass.theme.fontSize + (index === 0 ? 3 : 1)
                        font.bold: index === 0
                        Accessible.ignored: true
                    }
                }

                // Target marker: a hollow diamond outside the ring.
                Rectangle {
                    readonly property point place: compass.pointAt(compass.normalized(compass.bearing), compass.radius)
                    x: place.x - width / 2
                    y: place.y - height / 2
                    width: 9
                    height: 9
                    rotation: compass.normalized(compass.bearing) + 45
                    visible: compass.hasBearing
                    color: compass.theme.signalBackground
                    border.color: compass.theme.readoutText
                    border.width: 2
                    antialiasing: true
                }
            }
        }

        // Fixed index: the direction the device points to.
        Shape {
            x: parent.width / 2 - 6
            y: 1
            width: 12
            height: 12

            ShapePath {
                strokeColor: compass.theme.readoutText
                strokeWidth: 1.5
                fillColor: "transparent"
                PathPolyline { path: [Qt.point(1, 1), Qt.point(6, 10), Qt.point(11, 1)] }
            }
        }
    }

    Column {
        anchors.centerIn: parent
        visible: compass.radius > 50

        EmissiveText {
            anchors.horizontalCenter: parent.horizontalCenter
            theme: compass.theme
            text: compass.headingText + "°"
            color: compass.enabled ? compass.theme.readoutText : compass.theme.disabledText
            font.family: compass.theme.monoFontFamily
            font.pixelSize: Math.max(compass.theme.fontSize, compass.radius * 0.22)
            font.features: ({ "tnum": 1 })
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: compass.wind
            color: compass.theme.textSecondary
            font.family: compass.theme.fontFamily
            font.pixelSize: Math.max(1, compass.theme.fontSize - 2)
            font.letterSpacing: 1.2
            Accessible.ignored: true
        }
    }
}
