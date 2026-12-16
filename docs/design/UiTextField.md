# UiTextField

`UiTextField` is a single-line editor in `krelantis.ui 1.0`. It extends the
Qt Quick text field template and inherits its editing API, including `text`,
`placeholderText`, `readOnly`, validators, selections and `accepted`.

| Property | Type | Behaviour |
|---|---|---|
| `theme` | `Theme` | Required. Effective tokens follow the supplied theme at runtime. |
| `errorText` | `string` | Defaults to empty. A message makes an enabled field show an error outline and mark. Qt exposes the message as the accessible description. |
| `Accessible.name` | `string` | Bind to the visible label so assistive tools can identify the field while its value changes. |

```qml
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    Ui.Theme { id: formTheme }

    Text {
        id: label
        text: qsTr("Alias")
        color: formTheme.text
        Accessible.ignored: true
    }

    Ui.UiTextField {
        id: aliasField
        theme: formTheme
        Accessible.name: label.text
        placeholderText: qsTr("Enter an alias")
        errorText: text.length > 0 && text.length < 3
                   ? qsTr("Use at least three characters.") : ""
    }

    Text {
        visible: text.length > 0
        text: aliasField.errorText
        color: formTheme.error
        Accessible.ignored: true
    }
}
```

The host validates the value and can display the message beside the field.
Use the standard `validator` property when the validity rule also controls
acceptance on Enter. Tab and Shift+Tab navigate between controls, and a
disabled field is skipped. The field uses the native single-line editing and
selection behaviour of Qt Quick.

The enabled field uses `fieldSurface` and `fieldBorder`, with `accent` for
hover and selection. `focus` draws a separate ring around the field during
keyboard or pointer focus. The ring and error outline can appear together.
Disabled fields use the shared disabled text, surface and border roles. All
states use static Qt Quick geometry and text on both renderers.
