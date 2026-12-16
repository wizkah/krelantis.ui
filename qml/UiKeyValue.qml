pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

GridLayout {
    id: pair
    enum Arrangement { Stacked, Inline }

    required property Theme theme
    required property string label
    required property string value
    property int arrangement: UiKeyValue.Stacked
    property alias spacing: pair.rowSpacing

    columns: arrangement === UiKeyValue.Inline ? 2 : 1
    uniformCellWidths: columns === 2
    columnSpacing: theme.spacing
    rowSpacing: theme.spacing / 4
    Accessible.role: Accessible.StaticText
    Accessible.name: qsTr("%1: %2").arg(label).arg(value)

    Text {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: pair.label
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: pair.enabled ? pair.theme.textSecondary : pair.theme.disabledText
        font.family: pair.theme.fontFamily
        font.pixelSize: Math.max(1, pair.theme.fontSize - 2)
        font.capitalization: Font.AllUppercase
        font.letterSpacing: 1.2
        Accessible.ignored: true
    }

    EmissiveText {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        text: pair.value
        theme: pair.theme
        emission: 1.15
        textFormat: Text.PlainText
        wrapMode: Text.Wrap
        color: pair.enabled ? pair.theme.text : pair.theme.disabledText
        font.family: pair.theme.monoFontFamily
        font.pixelSize: pair.theme.fontSize + 4
        horizontalAlignment: pair.columns === 2 ? Text.AlignRight : Text.AlignLeft
        Accessible.ignored: true
    }
}
