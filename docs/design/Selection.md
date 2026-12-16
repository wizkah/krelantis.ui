# Selection and switches

## UiSelect

`UiSelect` provides a non-editable single selection in `krelantis.ui 1.0`.
It inherits the standard Qt Quick ComboBox model and selection API.
[Qt Quick ComboBox documentation](https://doc.qt.io/qt-6.8/qml-qtquick-controls-combobox.html)

| Property or signal | Behaviour |
|---|---|
| `theme` | Required `Theme` instance. |
| `model` | Choices as a list of strings or a Qt model. Set `textRole` and `valueRole` for models with named label and value roles. |
| `currentIndex`, `currentValue` | The current row and its model value. Index `-1` shows `placeholderText`. |
| `activated(index)` | Qt emits this signal when the user selects a row or changes the selection with the keyboard. |
| `Accessible.name` | Set to the visible field label. Qt exposes the selection as a combo box. |

Tab brings focus to the field. Space opens the list, arrow keys move the
highlight, Enter commits the highlighted option, and Escape closes the list
and keeps the previous selection. A pointer can open the list and choose a
row. The selected row has a leading mark and the highlighted row uses the
accent fill.

## UiSwitch

`UiSwitch` uses the standard Qt Quick Switch template. Pass the required
`theme`, use `text` for its label, and bind `checked` to the setting. Handle
`toggled` for user changes. The label also supplies the accessible name. For
a switch with an external label, set `Accessible.name` explicitly.
[Qt Quick Switch documentation](https://doc.qt.io/qt-6.8/qml-qtquick-controls-switch.html)

Space, a pointer click, and dragging the thumb change the setting. The free
side of the track shows an `I` when on and a muted outlined `0` when off.
The thumb and mark swap sides in right-to-left layouts. A disabled switch
keeps its mark and thumb position, uses the disabled palette and is skipped
during keyboard focus navigation.

```qml
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    Ui.Theme { id: settingsTheme }

    Text {
        id: modeLabel
        text: qsTr("Sync mode")
        color: settingsTheme.text
        Accessible.ignored: true
    }

    Ui.UiSelect {
        theme: settingsTheme
        Accessible.name: modeLabel.text
        model: [qsTr("Automatic"), qsTr("When idle"), qsTr("Manual")]
    }

    Ui.UiSwitch {
        theme: settingsTheme
        text: qsTr("Notifications")
        checked: true
    }
}
```

The selection uses `fieldSurface` and `fieldBorder` in its rest state and
`accent` for the highlighted row. The switch uses a 34 × 16 px track and
a 12 px thumb. Its checked track uses a translucent family fill, the
`accent` outline, and lighter shades for the thumb and mark. Its unchecked
track uses the neutral switch roles. Both controls use shared focus and
disabled colours and render with static Qt Quick text and geometry.
