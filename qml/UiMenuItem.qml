pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

// One entry of a UiMenu. A checkable entry shows a mark; a disabled entry stays visible but cannot be chosen.
Controls.MenuItem {
    id: item

    required property Theme theme

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(30, theme.minimumTargetSize, implicitContentHeight + topPadding + bottomPadding)
    padding: theme.spacing
    spacing: theme.spacing
    readonly property bool reservesMark: (menu as UiMenu)?.hasCheckableEntry ?? checkable

    leftPadding: padding + (reservesMark ? theme.fontSize + spacing : 0)
    hoverEnabled: true
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize

    indicator: Text {
        x: item.mirrored ? item.width - width - item.padding : item.padding
        anchors.verticalCenter: parent.verticalCenter
        width: item.theme.fontSize
        text: item.checkable && item.checked ? "✓" : ""
        font: item.font
        color: item.highlighted ? item.theme.background : item.theme.accent
        Accessible.ignored: true
    }

    contentItem: Text {
        text: item.text
        font: item.font
        color: {
            if (!item.enabled)
                return item.theme.disabledText
            return item.highlighted ? item.theme.background : item.theme.text
        }
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    background: Rectangle {
        implicitHeight: 30
        color: item.highlighted && item.enabled ? item.theme.accent : "transparent"
    }
}
