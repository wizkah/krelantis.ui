# UiListView

`UiListView` is a vertically scrolling, single-selection list in
`krelantis.ui 1.0`. It extends Qt Quick ListView and reuses its row
delegates while scrolling. [Qt Quick ListView documentation](https://doc.qt.io/qt-6.8/qml-qtquick-listview.html)

| Property or signal | Behaviour |
|---|---|
| `theme` | Required `Theme` instance. |
| `model`, `textRole` | Use a string array with an empty `textRole`, or supply named roles and set `textRole` to the label. |
| `detailRole` | Optional role for trailing detail text. |
| `emptyText` | Message for an empty model, with “No items” as the default. |
| `currentIndex` | Zero-based selection. Set to `-1` to clear it. |
| `activated(index)` | Emitted on Enter or a double click. The host can use the index to open or inspect the row. |
| `Accessible.name` | Set a concise label for the whole list. Qt exposes each row's label, detail and selected state. |

```qml
import QtQuick
import krelantis.ui 1.0 as Ui

Item {
    Ui.Theme { id: workspaceTheme }

    Ui.UiListView {
        anchors.fill: parent
        theme: workspaceTheme
        Accessible.name: qsTr("Recent events")
        model: [
            { label: qsTr("Session started"), time: "09:04" },
            { label: qsTr("Settings updated"), time: "09:08" }
        ]
        textRole: "label"
        detailRole: "time"
        onActivated: index => console.log(index)
    }
}
```

Tab brings focus to a populated, enabled list. Click an item to select it,
use Up and Down to move the selection, and use Home and End to jump to the
first and last rows. The list scrolls to the keyboard selection. Empty and
disabled lists are skipped during Tab navigation.

The selected row uses the family's `listSelectedFill`, accent outline and
leading mark. The list's focus ring is separate from row selection. Resting
rows use `listDivider` and the shared background and text roles. The list
uses static geometry on both renderers. [Token catalogue](Tokens.md)
