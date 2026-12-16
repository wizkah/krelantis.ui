pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

RowLayout {
    id: heading

    enum Variant { Page, Section, Readout }

    required property Theme theme
    property string text: ""
    property string subtitle: ""
    property string glyph: ""
    property int variant: UiTitle.Page

    readonly property bool pageStyle: variant === UiTitle.Page
    readonly property bool displayReadout: variant === UiTitle.Readout

    spacing: theme.spacing

    Accessible.role: Accessible.Heading
    Accessible.name: text || subtitle
    Accessible.description: text ? subtitle : ""
    Accessible.ignored: text.length === 0 && subtitle.length === 0

    Item {
        Layout.alignment: Qt.AlignTop
        implicitWidth: glyphLabel.implicitWidth
        implicitHeight: heading.text.length > 0 ? titleLabel.implicitHeight
                        : heading.subtitle.length > 0 ? subtitleLabel.implicitHeight
                        : glyphLabel.implicitHeight
        visible: heading.glyph.length > 0

        EmissiveText {
            id: glyphLabel
            theme: heading.theme
            emission: 0.55
            streakAllowed: true
            anchors.centerIn: parent
            text: heading.glyph
            color: heading.enabled ? heading.theme.accent : heading.theme.disabledText
            font.family: heading.theme.fontFamily
            font.pixelSize: heading.theme.fontSize + 6
            Accessible.ignored: true
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        visible: heading.text.length > 0 || heading.subtitle.length > 0
        spacing: 0

        EmissiveText {
            id: titleLabel
            theme: heading.theme
            // The broad halo around large glyphs must leave their edges legible.
            emission: heading.displayReadout ? 0.30 : heading.pageStyle ? 0.6 : 0.55
            tintMix: heading.displayReadout ? 0.6 : 0
            streakAllowed: true
            Layout.fillWidth: true
            visible: text.length > 0
            text: heading.text
            color: !heading.enabled ? heading.theme.disabledText
                   : heading.displayReadout ? heading.theme.readoutText : heading.theme.text
            font.family: heading.theme.displayFontFamily
            font.pixelSize: heading.theme.fontSize + (heading.displayReadout ? 42 : heading.pageStyle ? 14 : 7)
            font.weight: heading.pageStyle || heading.displayReadout ? Font.Light : Font.DemiBold
            font.capitalization: Font.AllUppercase
            font.letterSpacing: heading.pageStyle ? 4 : 2.2
            font.features: heading.displayReadout ? ({ tnum: 1 }) : ({})
            elide: Text.ElideRight
            Accessible.ignored: true
        }

        EmissiveText {
            id: subtitleLabel
            theme: heading.theme
            emission: heading.pageStyle ? 0.38 : 0.3
            Layout.fillWidth: true
            visible: text.length > 0
            text: heading.subtitle
            color: !heading.enabled ? heading.theme.disabledText
                   : heading.pageStyle ? heading.theme.accent : heading.theme.textSecondary
            font.family: heading.theme.monoFontFamily
            font.pixelSize: Math.max(1, heading.theme.fontSize - 2)
            font.capitalization: Font.AllUppercase
            font.letterSpacing: heading.pageStyle ? 1.6 : 1.5
            elide: Text.ElideRight
            Accessible.ignored: true
        }
    }
}
