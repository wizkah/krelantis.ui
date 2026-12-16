# Title

`UiTitle` displays a heading with optional supporting text and a decorative
symbol. It uses the same theme roles for a standalone page heading and a
compact section heading inside a panel.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour, typography and spacing. |
| `variant: int` | `UiTitle.Page` (default) uses a light 26 px display title and an accent-coloured subtitle. `UiTitle.Section` uses a semibold 19 px display title and a secondary-coloured subtitle. `UiTitle.Readout` uses a light 54 px face with tabular digits and the theme's `readoutText` colour. Sizes follow the theme's `fontSize`. |
| `text: string` | Heading text. |
| `subtitle: string` | Optional monospace subtitle, 10 px by default. |
| `glyph: string` | Optional decorative symbol to the left of the text. |

```qml
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    Ui.UiTitle {
        Layout.fillWidth: true
        theme: Ui.Theme { family: "amber" }
        text: qsTr("Workspace")
        subtitle: qsTr("Local session")
    }
}
```

The theme supplies `displayFontFamily` for the title and `monoFontFamily`
for the subtitle. Both display in uppercase and elide when constrained.
The heading has an accessible heading role and uses the original text
as its name. The subtitle provides the description, or the name when it
appears by itself. A decorative glyph leaves the accessible name intact.
The heading and its glyph emit stationary light when bloom is active
on the RHI renderer. Large readouts use a lower emission strength to
preserve the contrast of their digits. The software renderer displays
plain text.
