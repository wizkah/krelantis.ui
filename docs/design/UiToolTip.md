# UiToolTip

`UiToolTip` shows a short hint for a control, for example the name of an icon that has no visible label. It extends the Qt Quick Templates `ToolTip` and is styled by a required `Theme`.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour, typography and spacing. |
| `text: string` | The hint. Keep it to a short phrase. |
| `delay: int` | Milliseconds the pointer rests before the hint appears. Default 500. |
| `maximumWidth: real` | Width at which the text wraps. Default 280. |
| `gap: real` | Distance between the control and the hint. Default 6. |
| `visible: bool` | Bind it to the pointer state of the control. |
| `popupType` | Pass `Popup.Window` in a small host window. |

```qml
Ui.UiButton {
    id: save
    theme: workspaceTheme
    text: qsTr("Save")

    HoverHandler { id: hover }

    Ui.UiToolTip {
        theme: workspaceTheme
        text: qsTr("Save the document")
        visible: hover.hovered
    }
}
```

The tooltip is parented to its control and centred below it with `gap` (6 pixels by default) between them. Where the window has no room below, it opens above the control instead. It never covers the control, which therefore stays clickable while the hint shows. The text is exposed as a tooltip to assistive technology. A tooltip is an item popup by default and is confined to its window. A host with a small window, such as a dock bar, sets `popupType: Popup.Window`; this behaves as described for [UiMenu](Led-and-menu.md) and is not yet verified for tooltips.

A hint supplements a visible control. Do not use it as the only place for information that a keyboard or touch user needs.
