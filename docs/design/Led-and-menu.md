# Presence marker and menu

## Presence marker

`UiStatusLed` is a small marker for an icon or a list row. The shape carries the state, so colour is never the only cue.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour and size. |
| `state: int` | `UiStatusLed.Inactive` (empty ring, default), `Standby` (half-filled ring) or `Active` (filled disc). |
| `text: string` | Accessible name of the marked item, for example an application's name. |

Active uses `success`, Standby uses `warning` and Inactive uses `textSecondary`. A disabled marker uses `disabledText`. The accessible description names the state. The marker uses static Qt Quick shapes and renders on the software backend. Its default size follows `fontSize`; set `width` and `height` to scale it.

Use `UiStatusIndicator` instead when a visible label explains a message or severity.

## Menu

`UiMenu` is a popup list of commands, for example the context menu of a list entry. It extends the Qt Quick Templates `Menu` and keeps its keyboard behaviour: Up and Down move the highlight, Enter or Space chooses, Escape closes.

| Type | Use |
|---|---|
| `UiMenu` | Required `theme`. Open it with `popup()` or `open()`. Set `title` to name the menu for assistive technology. |
| `UiMenuItem` | Required `theme`. Set `text`, listen to `triggered()`. `checkable` shows a mark. A disabled entry stays visible and cannot be chosen. |
| `UiMenuSeparator` | Required `theme`. Divides groups of entries. |

```qml
Ui.UiMenu {
    id: entryMenu
    theme: workspaceTheme
    Ui.UiMenuItem { theme: workspaceTheme; text: qsTr("Move up"); onTriggered: list.moveUp() }
    Ui.UiMenuSeparator { theme: workspaceTheme }
    Ui.UiMenuItem { theme: workspaceTheme; text: qsTr("Hidden"); checkable: true }
}
```

The menu is an item popup by default and is confined to its window. In a small host window, such as a dock bar, it shrinks to the window width and truncates its labels. Such a host sets `popupType: Popup.Window` so the menu opens in its own window and shows its full size. This was checked on Windows 11 in a frameless, always-on-top tool window that does not accept focus, with the menu opened at a fixed position. Keyboard navigation in a window that never takes focus, placement at screen edges, multiple screens and macOS are not verified.
