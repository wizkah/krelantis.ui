# Status indicators and key-value pairs

## Status indicator

`UiStatusIndicator` shows a status symbol beside a short, descriptive
label. The symbol and its colour identify the severity.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour, typography and spacing. |
| `text: string` | Required visible label and accessible name. |
| `status: int` | Use `UiStatusIndicator.Info`, `Success`, `Warning` or `Error`. Unknown values use the information state. |

The marker uses `info`, `success`, `warning` or `error` according to
the severity. The label uses `text`. Both use `disabledText` when
disabled. The accessible description conveys the current severity.

## Key-value pair

`UiKeyValue` keeps a small uppercase label and a larger monospace value
together as one layout item. Place several pairs in a Qt Quick `Flow`
when they should wrap as a group.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour, typography and spacing. |
| `label: string` | Required name of the displayed value. |
| `value: string` | Required display value. Format numbers and include units in the host. A bound value can update while displayed. |
| `arrangement: int` | `UiKeyValue.Stacked` by default. `UiKeyValue.Inline` puts the label on the left and the right-aligned value on the right. |

Place inline pairs in a `ColumnLayout` and give each pair
`Layout.fillWidth: true` so their values share a right edge. Each half
can wrap independently in a narrow layout.

The label uses `textSecondary` and `fontFamily`. The value uses `text`
and `monoFontFamily`. Both use `disabledText` when disabled. The
accessible name combines the current label and value, including when
either wraps. Both components expose static text and stay out of tab
navigation. Their text and geometry render on the Qt Quick software
backend. On the RHI renderer the value participates in the shared
bloom settings when enabled.

```qml
import QtQuick
import krelantis.ui 1.0 as Ui

Flow {
    spacing: theme.spacing * 2
    Ui.Theme { id: theme }

    Ui.UiStatusIndicator {
        theme: theme
        status: Ui.UiStatusIndicator.Warning
        text: qsTr("Weak signal")
    }

    Ui.UiKeyValue {
        theme: theme
        label: qsTr("Frame time")
        value: qsTr("%L1 ms").arg(16.7)
    }
}
```
