pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "Tokens.js" as Tokens

// Line chart for up to three series over a fixed number of samples, newest at the right.
// Series differ in lightness and dash pattern, never by hue alone.
FocusScope {
    id: chart

    required property Theme theme
    // [{ name: string, values: [number] }]; a non-finite value leaves a gap.
    property var series: []
    property real minimum: 0
    property real maximum: 100
    property int capacity: 120
    property real sampleInterval: 0         // seconds between samples; 0 hides time labels
    property string unit: ""
    property int decimals: 0
    property bool compact: false            // trace only: no axes, legend or cursor
    property string title: qsTr("Chart")
    // Samples back from the newest one; -1 hides the cursor.
    property int cursorAge: -1
    // Share of the afterglow strength. A scrolling trace looks doubled at full strength.
    property real persistenceScale: 0.3

    readonly property int slots: Math.max(2, capacity)
    readonly property int seriesCount: Math.min(3, series?.length ?? 0)
    readonly property int sampleCount: {
        let longest = 0
        for (let i = 0; i < seriesCount; ++i)
            longest = Math.max(longest, Math.min(slots, series[i].values?.length ?? 0))
        return longest
    }
    readonly property bool cursorShown: !compact && cursorAge >= 0 && sampleCount > 0

    // Between two samples the traces glide left instead of jumping. The cursor holds them still.
    readonly property bool scrolling: sampleInterval > 0 && visible && !cursorShown
        && !(theme.effects?.reducedMotion ?? false)
    // Samples the traces still have to travel to their resting position.
    property real lag: 0
    readonly property real step: plotWidth / (slots - 1)

    readonly property real plotLeft: compact ? 4 : 36
    readonly property real plotTop: compact ? 4 : legend.height + 14
    readonly property real plotWidth: Math.max(1, width - plotLeft - (compact ? 4 : 10))
    readonly property real plotHeight: Math.max(1, height - plotTop - (compact || sampleInterval <= 0 ? 8 : 20))

    readonly property var seriesColors: [theme.accent, theme.readoutText, theme.textSecondary]
    readonly property var seriesDashes: [[1, 0], [5, 3], [1.5, 3]]

    implicitWidth: 320
    implicitHeight: 180
    activeFocusOnTab: !compact
    Accessible.role: Accessible.Chart
    Accessible.name: title
    Accessible.description: describe(cursorShown ? cursorAge : 0)

    function valueAt(index: int, age: int): real {
        const values = series[index]?.values
        const value = values ? values[values.length - 1 - age] : undefined
        return typeof value === "number" ? value : NaN
    }

    function formatted(value: real): string {
        if (!Number.isFinite(value))
            return "–"
        const text = value.toFixed(decimals)
        return unit.length > 0 ? text + " " + unit : text
    }

    function describe(age: int): string {
        const parts = []
        for (let i = 0; i < seriesCount; ++i)
            parts.push(qsTr("%1 %2").arg(series[i].name ?? "").arg(formatted(valueAt(i, age))))
        return parts.join(", ")
    }

    function xAt(age: int): real {
        return plotLeft + (1 - age / (slots - 1)) * plotWidth
    }

    function yAt(value: real): real {
        const span = maximum - minimum
        const fraction = span > 0 ? Tokens.bounded((value - minimum) / span, 0, 1) : 0
        return plotTop + (1 - fraction) * plotHeight
    }

    // Consecutive finite samples of one series as polylines.
    function runs(index: int): var {
        const result = []
        let run = []
        const count = index < seriesCount ? Math.min(slots, series[index].values?.length ?? 0) : 0
        for (let age = count - 1; age >= 0; --age) {
            const value = valueAt(index, age)
            if (Number.isFinite(value)) {
                run.push(Qt.point(xAt(age), yAt(value)))
            } else if (run.length > 0) {
                result.push(run)
                run = []
            }
        }
        if (run.length > 0)
            result.push(run)
        return result
    }

    function areaUnder(lines: var): var {
        const floor = plotTop + plotHeight
        return lines.filter(run => run.length > 1).map(run =>
            [Qt.point(run[0].x, floor)].concat(run, [Qt.point(run[run.length - 1].x, floor), Qt.point(run[0].x, floor)]))
    }

    function moveCursor(older: int): void {
        if (compact || sampleCount === 0)
            return
        cursorAge = Math.max(0, Math.min(sampleCount - 1, cursorAge < 0 ? 0 : cursorAge + older))
    }

    // Every new series array counts as one new sample. A late or early host is evened out
    // because the remaining distance carries over into the next interval.
    onSeriesChanged: {
        if (!scrolling)
            return
        const distance = Math.min(2, lag + 1)
        glide.stop()
        lag = distance
        glide.from = distance
        glide.start()
    }
    onScrollingChanged: {
        if (!scrolling) {
            glide.stop()
            lag = 0
        }
    }

    NumberAnimation {
        id: glide
        target: chart
        property: "lag"
        to: 0
        duration: Math.max(1, chart.sampleInterval * 1000)
    }

    Keys.onLeftPressed: moveCursor(1)
    Keys.onRightPressed: moveCursor(-1)
    Keys.onEscapePressed: event => {
        event.accepted = cursorAge >= 0
        cursorAge = -1
    }
    onActiveFocusChanged: if (!activeFocus && !pointer.hovered) cursorAge = -1

    InstrumentFrame {
        anchors.fill: parent
        theme: chart.theme
        persistenceKey: chart.series
        persistenceScale: chart.persistenceScale

        // Horizontal grid and value axis.
        Repeater {
            model: chart.compact ? 0 : 5

            Item {
                id: line
                required property int index
                y: chart.plotTop + chart.plotHeight * index / 4 - 1

                Rectangle {
                    x: chart.plotLeft - 1
                    width: chart.plotWidth
                    height: 1
                    color: Qt.alpha(chart.theme.signalBars, line.index === 4 ? 0.7 : 0.28)
                }
                Text {
                    width: chart.plotLeft - 8
                    y: -height / 2
                    horizontalAlignment: Text.AlignRight
                    text: (chart.maximum - (chart.maximum - chart.minimum) * line.index / 4).toFixed(chart.decimals)
                    color: chart.theme.textSecondary
                    font.family: chart.theme.monoFontFamily
                    font.pixelSize: Math.max(1, chart.theme.fontSize - 3)
                    Accessible.ignored: true
                }
            }
        }

        // Vertical grid and time axis.
        Repeater {
            model: chart.compact ? 0 : 5

            Item {
                id: column
                required property int index
                x: chart.plotLeft + chart.plotWidth * index / 4 - 1

                Rectangle {
                    y: chart.plotTop - 1
                    width: 1
                    height: chart.plotHeight
                    color: Qt.alpha(chart.theme.signalBars, 0.18)
                }
                Text {
                    x: column.index === 4 ? -width : column.index === 0 ? 0 : -width / 2
                    y: chart.plotTop + chart.plotHeight + 3
                    visible: chart.sampleInterval > 0
                    text: qsTr("%1 s").arg((-(4 - column.index) * (chart.slots - 1) * chart.sampleInterval / 4).toFixed(0))
                    color: chart.theme.textSecondary
                    font.family: chart.theme.monoFontFamily
                    font.pixelSize: Math.max(1, chart.theme.fontSize - 3)
                    Accessible.ignored: true
                }
            }
        }

        // Cuts off the sample that is still gliding in. While scrolling, the left edge starts one
        // step in, where the trace stays filled after the oldest sample has been dropped.
        Item {
            id: viewport
            readonly property real inset: chart.sampleInterval > 0 && chart.sampleCount >= chart.slots ? chart.step : 0
            x: chart.plotLeft - 1 + inset
            y: chart.plotTop - 4
            width: chart.plotWidth - inset
            height: chart.plotHeight + 6
            clip: true

            Shape {
                id: traces
                x: -viewport.x - 1 + chart.lag * chart.step
                y: -viewport.y - 1
                width: chart.width
                height: chart.height
                preferredRendererType: Shape.CurveRenderer

                readonly property var first: chart.runs(0)

                ShapePath {
                    strokeColor: "transparent"
                    fillColor: Qt.alpha(chart.theme.signalBars, 0.16)
                    PathMultiline { paths: chart.areaUnder(traces.first) }
                }
                ShapePath {
                    strokeColor: chart.seriesColors[2]
                    strokeWidth: 1.4
                    strokeStyle: ShapePath.DashLine
                    dashPattern: chart.seriesDashes[2]
                    fillColor: "transparent"
                    PathMultiline { paths: chart.runs(2) }
                }
                ShapePath {
                    strokeColor: chart.seriesColors[1]
                    strokeWidth: 1.4
                    strokeStyle: ShapePath.DashLine
                    dashPattern: chart.seriesDashes[1]
                    fillColor: "transparent"
                    PathMultiline { paths: chart.runs(1) }
                }
                ShapePath {
                    strokeColor: chart.enabled ? chart.seriesColors[0] : chart.theme.disabledText
                    strokeWidth: 1.8
                    joinStyle: ShapePath.RoundJoin
                    fillColor: "transparent"
                    PathMultiline { paths: traces.first }
                }
            }
        }

        // Newest sample of each series.
        Repeater {
            model: chart.seriesCount

            Rectangle {
                required property int index
                readonly property real value: chart.valueAt(index, 0)
                // Height of the trace where it currently leaves the right edge.
                readonly property real edge: {
                    const before = chart.valueAt(index, 1)
                    return Number.isFinite(before) ? value + (before - value) * Math.min(1, chart.lag) : value
                }
                x: chart.xAt(0) - width / 2 - 1
                y: chart.yAt(edge) - height / 2 - 1
                width: 5
                height: 5
                rotation: 45
                visible: Number.isFinite(value)
                color: chart.seriesColors[index]
            }
        }

        Rectangle {
            x: chart.xAt(chart.cursorAge) - 1
            y: chart.plotTop - 1
            width: 1
            height: chart.plotHeight
            visible: chart.cursorShown
            color: chart.theme.readoutText
        }
    }

    HoverHandler {
        id: pointer
        enabled: !chart.compact
        onPointChanged: {
            const fraction = (point.position.x - chart.plotLeft) / chart.plotWidth
            const age = Math.round((1 - fraction) * (chart.slots - 1))
            chart.cursorAge = hovered && age >= 0 && age < chart.sampleCount ? age : -1
        }
        onHoveredChanged: if (!hovered && !chart.activeFocus) chart.cursorAge = -1
    }

    // Legend with the current value, or the value under the cursor.
    Flow {
        id: legend
        x: 10
        y: 7
        width: chart.width - 20
        height: chart.compact ? 0 : implicitHeight
        visible: !chart.compact
        spacing: 2 * chart.theme.spacing

        Repeater {
            model: chart.seriesCount

            Row {
                id: entry
                required property int index
                spacing: chart.theme.spacing / 2

                Shape {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 2
                    ShapePath {
                        strokeColor: chart.seriesColors[entry.index]
                        strokeWidth: 2
                        strokeStyle: entry.index === 0 ? ShapePath.SolidLine : ShapePath.DashLine
                        dashPattern: chart.seriesDashes[entry.index]
                        startY: 1
                        PathLine { x: 16; y: 1 }
                    }
                }
                Text {
                    text: chart.series[entry.index]?.name ?? ""
                    textFormat: Text.PlainText
                    color: chart.theme.textSecondary
                    font.family: chart.theme.fontFamily
                    font.pixelSize: Math.max(1, chart.theme.fontSize - 2)
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.2
                    Accessible.ignored: true
                }
                Text {
                    text: chart.formatted(chart.valueAt(entry.index, chart.cursorShown ? chart.cursorAge : 0))
                    textFormat: Text.PlainText
                    color: chart.theme.readoutText
                    font.family: chart.theme.monoFontFamily
                    font.pixelSize: Math.max(1, chart.theme.fontSize - 1)
                    font.features: ({ "tnum": 1 })
                    Accessible.ignored: true
                }
            }
        }

        Text {
            visible: chart.cursorShown && chart.sampleInterval > 0
            text: qsTr("t −%1 s").arg((chart.cursorAge * chart.sampleInterval).toFixed(1))
            color: chart.theme.textSecondary
            font.family: chart.theme.monoFontFamily
            font.pixelSize: Math.max(1, chart.theme.fontSize - 2)
            Accessible.ignored: true
        }
    }

    FocusRing {
        visible: chart.activeFocus
        theme: chart.theme
    }
}
