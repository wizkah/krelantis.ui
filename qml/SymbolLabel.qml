import QtQuick
import QtQuick.Templates as Controls

// Control label with an optional symbol beside or above it. The root stays a Text because hosts set
// text properties such as textFormat on a control's contentItem.
Text {
    id: root

    required property Theme theme
    required property string label
    property string symbol
    property string symbolPath
    property int display: Controls.AbstractButton.TextBesideIcon
    property bool mirrored: false

    readonly property bool showsSymbol: glyph.valid && display !== Controls.AbstractButton.TextOnly
    readonly property bool symbolOnly: showsSymbol && (display === Controls.AbstractButton.IconOnly || label.length === 0)
    readonly property bool stacked: showsSymbol && !symbolOnly && display === Controls.AbstractButton.TextUnderIcon
    readonly property bool beside: showsSymbol && !symbolOnly && !stacked
    readonly property real symbolSize: Math.round(theme.fontSize * (stacked ? 1.75 : 1.5))
    readonly property real symbolSpace: symbolSize + (stacked ? 4 : theme.spacing)

    text: symbolOnly ? "" : label
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize
    font.weight: Font.DemiBold
    font.letterSpacing: 1.2
    font.capitalization: Font.AllUppercase
    elide: Text.ElideRight
    verticalAlignment: Text.AlignVCenter
    leftPadding: symbolOnly ? symbolSize : beside && !mirrored ? symbolSpace : 0
    rightPadding: beside && mirrored ? symbolSpace : 0
    topPadding: stacked ? symbolSpace : 0
    Accessible.ignored: true

    UiSymbol {
        id: glyph

        // Left edge of the painted text, which moves with the alignment.
        readonly property real textLeft: {
            const free = root.width - root.leftPadding - root.rightPadding - root.contentWidth
            if (root.horizontalAlignment === Text.AlignHCenter)
                return root.leftPadding + free / 2
            return root.horizontalAlignment === Text.AlignRight ? root.leftPadding + free : root.leftPadding
        }

        theme: root.theme
        name: root.symbol
        path: root.symbolPath
        color: root.color
        visible: root.showsSymbol
        width: root.symbolSize
        height: width
        x: {
            if (root.beside)
                return Math.round(root.mirrored ? textLeft + root.contentWidth + root.theme.spacing : textLeft - root.symbolSpace)
            if (root.stacked && root.horizontalAlignment !== Text.AlignHCenter)
                return Math.round(root.horizontalAlignment === Text.AlignRight ? root.width - width : 0)
            return Math.round((root.width - width) / 2)
        }
        y: Math.round((root.height - height - (root.stacked ? root.contentHeight + 4 : 0)) / 2)
    }
}
