pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

// A short hint for a control, for example the name of a dock icon. Parent it to the control and show it while
// the pointer rests on the control: `visible: hover.hovered`. The hint appears after `delay` and wraps at
// `maximumWidth`.
Controls.ToolTip {
    id: tip

    required property Theme theme
    property real maximumWidth: 280
    // Distance between the control and the hint, so the hint never covers the control it describes.
    property real gap: 6
    // Decided each time the hint is about to show: below the control, or above it where the window has no room.
    property bool below: true

    readonly property TextMetrics metrics: TextMetrics {
        font: tip.font
        text: tip.text
    }

    implicitWidth: Math.min(maximumWidth, Math.ceil(metrics.advanceWidth) + leftPadding + rightPadding)
    implicitHeight: contentItem.implicitHeight + topPadding + bottomPadding
    padding: theme.spacing
    leftPadding: padding + 2
    rightPadding: padding + 2
    margins: 6
    x: parent ? Math.round((parent.width - width) / 2) : 0
    y: parent ? (below ? parent.height + gap : -height - gap) : 0
    onAboutToShow: {
        if (!parent || !parent.Window.window)
            return
        const bottom = parent.mapToItem(null, 0, parent.height).y
        below = bottom + gap + implicitHeight + margins <= parent.Window.window.height
    }
    delay: 500
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize - 1

    contentItem: Text {
        text: tip.text
        font: tip.font
        color: tip.theme.text
        wrapMode: Text.Wrap
        verticalAlignment: Text.AlignVCenter
        Accessible.role: Accessible.ToolTip
        Accessible.name: tip.text
    }

    background: Rectangle {
        color: tip.theme.surface
        border.color: tip.theme.fieldBorder
        radius: tip.theme.radius
    }
}
