# Panel

`UiPanel` groups related content in a family-tinted surface with chamfered
corners. It uses Qt Quick's Pane sizing and content properties.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for the panel surface, heading and spacing. Pass a theme to each child control that requires one. |
| `title: string` | Optional heading and default accessible name. |
| `subtitle: string` | Optional secondary heading and default accessible description. |
| `glyph: string` | Optional decorative symbol to the left of the heading. An empty value takes up no space. |
| `headerTools` | Optional items arranged next to the heading. |
| `contentData`, `contentItem` | Declare content directly inside the panel. Use a single item or layout to size the panel from the content's implicit dimensions. For several directly positioned items, set `contentWidth` and `contentHeight`. |

A panel with no heading, glyph or header tools uses only its regular content padding.
Set `Accessible.name` on a headingless panel when its group needs a name.
The panel exposes a grouping role, and its enabled children participate in
normal keyboard navigation. Disabling the panel disables its children and
applies the shared disabled frame and text colours.

```qml
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Ui.UiPanel {
    id: settings
    theme: Ui.Theme { family: "neutral" }
    title: qsTr("Session settings")
    subtitle: qsTr("Local workspace")
    glyph: "◉"
    headerTools: Ui.UiButton {
        theme: settings.theme
        text: qsTr("Reset")
        onClicked: notifications.checked = true
    }

    ColumnLayout {
        width: parent.width

        Ui.UiSwitch {
            id: notifications
            theme: settings.theme
            text: qsTr("Session notifications")
            checked: true
        }
    }
}
```

The frame uses `panelSurface`, `panelBorder` and `accent`. The header uses
the section variant of [UiTitle](UiTitle.md) and starts 6 logical pixels
from the top. The panel exposes the text as the accessible name of the
group. Content padding defaults to twice `spacing` on the sides and bottom.
The default shape and heading render on both the default and Qt Quick
software backends. `Theme.effects` can enable the
[shared material](Effects.md) behind the panel content.
