# Icon and hotkey field

## Icon

`UiIcon` shows an item's icon at any scale. It renders the image at device resolution with smoothing and mip-mapping, so vector and high-resolution sources stay sharp. Without a usable image it draws a generated icon: the first letter of `name` in a rounded frame, tinted by a colour family.

| Property | Use |
|---|---|
| `theme: Theme` | Required theme for colour and typography. |
| `source: url` | Image to show. Empty or an image that fails to load selects the generated icon. |
| `name: string` | Accessible name, the letter of the generated icon and the source of its default family. |
| `family: string` | Colour family of the generated icon. Empty derives one from `name`, so a name always gets the same family. |
| `unavailable: bool` | Greys the icon and adds a slash. The accessible description reads "Unavailable". |

The default size is 32 × 32; set `width` and `height` to scale it. The derived family is one of blue, green, amber, red and violet; neutral is only used when set explicitly. `familyFor(name)` exposes the derivation.

## Hotkey field

`UiHotkeyField` records a global-hotkey combination. Click it, or focus it and press Enter or Space, then press the combination.

| Property or signal | Use |
|---|---|
| `theme: Theme` | Required theme. |
| `sequence: string` | The combination as text, for example `Ctrl+Alt+Space`. Empty means no hotkey. The field assigns it when a combination is accepted, which replaces a binding. |
| `placeholderText: string` | Shown while `sequence` is empty. |
| `errorText: string` | Host message, for example when the combination is taken. Shown with a mark and not only in colour. |
| `recording: bool` | True while the field waits for a combination. Read-only. |
| `accepted(sequence)` | A combination was recorded. The host decides whether it can be registered and reports back through `errorText`. |
| `cleared()` | The hotkey was removed with Backspace or Delete. |

A combination needs Ctrl, Alt or Meta, or it is a function key. A plain key is refused and the field says so. Esc cancels, Backspace or Delete without a modifier clears, and Tab moves the focus on. Losing the focus stops recording. Modifier names follow Qt: on macOS Ctrl stands for Command unless the application changes Qt's default.

The field only records and formats. Registering the hotkey, choosing a fallback and showing the active one are the host's job. `interpret(key, modifiers)` and `keyName(key)` are exposed so a host can reuse the decision.
