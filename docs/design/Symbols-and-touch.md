# Symbols, buttons and touch sizes

## Symbol

`UiSymbol` draws a single-colour outline symbol as a vector path, so it stays sharp at any scale and follows the theme. Use `UiIcon` for the icon of an application or item.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme. |
| `name: string` | Name from the built-in set. `names` lists them all. |
| `path: string` | SVG path data on a 24 x 24 grid for a symbol of the host. Takes precedence over `name`. Keep coordinates between 2 and 22. |
| `color: color` | Stroke colour, the family accent by default. |
| `strokeWidth: real` | Stroke width on the grid, 1.75 by default. It scales with the symbol. |
| `description: string` | Accessible name. Without it the symbol is decorative and ignored by assistive technology. |
| `valid: bool` | Whether there is something to draw. An unknown name draws nothing. Read-only. |

The default size is 24 x 24. Symbols are not mirrored in right-to-left layouts; choose `back` and `forward` accordingly.

## Button

`UiButton` adds these properties to the standard button. Without them it looks and measures as before.

| Property | Use |
|---|---|
| `symbol: string`, `symbolPath: string` | Symbol by name or by path data, as for `UiSymbol`. |
| `display` | Standard Qt property. `TextBesideIcon` is the default; `TextUnderIcon`, `IconOnly` and `TextOnly` are supported. An `IconOnly` button is square. Set `text` anyway, it remains the accessible name. |
| `chamfered: bool` | Cuts the top left and bottom right corners to match `UiPanel`. |

## Touch sizes

Set `minimumTargetSize` on the theme to give buttons, toggle buttons, switches, sliders, tabs, menu entries, list rows, selects, text and hotkey fields at least that height. The default of zero keeps the compact desktop sizes. Text size is a separate role.

```qml
Ui.Theme {
    id: phoneTheme
    family: "teal"
    application: ({ minimumTargetSize: 44, fontSize: 14 })
}

Ui.UiTabBar {
    theme: phoneTheme
    fill: true
    display: AbstractButton.TextUnderIcon
    Accessible.name: qsTr("Main navigation")
    model: [
        { label: qsTr("Home"), symbol: "home" },
        { label: qsTr("Search"), symbol: "search" }
    ]
}
```
