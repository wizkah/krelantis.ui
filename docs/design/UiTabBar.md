# UiTabBar

`UiTabBar` is a single-selection navigation control in `krelantis.ui 1.0`.
Use it horizontally for tabs or vertically for a sidebar. The host owns the
page content and binds it to the selected index.

| Property | Behaviour |
|---|---|
| `theme` | Required `Theme` instance. |
| `model` | Array of labels or objects with a `label` string and optional `enabled` Boolean, `symbol` name or `symbolPath`. Replace the array to update the entries. |
| `orientation` | `Qt.Horizontal` by default. Use `Qt.Vertical` for side navigation. |
| `display` | Placement of the symbols: `AbstractButton.TextBesideIcon` (default), `TextUnderIcon`, `IconOnly` or `TextOnly`. Give every entry a symbol when you use `TextUnderIcon`, so that all entries have the same height. |
| `fill` | Lets horizontal entries share the available width. Entries keep their implicit width and scroll when they do not fit. Off by default. |
| `currentIndex` | Zero-based selection. Use `setCurrentIndex(index)` for programmatic changes while keeping an existing binding. |
| `Accessible.name` | Set a concise label for the navigation group. Qt exposes the group as a tab list and the entries as tabs with selected and disabled states. |

```qml
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

ColumnLayout {
    Ui.Theme { id: workspaceTheme }

    Ui.UiTabBar {
        id: section
        Layout.fillWidth: true
        theme: workspaceTheme
        Accessible.name: qsTr("Workspace views")
        model: [qsTr("Overview"), qsTr("Metrics")]
    }

    StackLayout {
        Layout.fillWidth: true
        currentIndex: section.currentIndex
        Text { text: qsTr("Recent activity"); color: workspaceTheme.text }
        Text { text: qsTr("Runtime measurements"); color: workspaceTheme.text }
    }
}
```

Tab moves focus to the navigation group. Horizontal tabs use Left and Right,
following the layout direction. A sidebar uses Up and Down. Home and End
select the first and last enabled destination. Arrow keys update the selected
page immediately, skip disabled entries and stop at the ends. A click
selects an enabled entry. The view scrolls along its main axis to reveal the
current entry when space is limited.

Tabs use the family fill and label roles and the shared focus and disabled
roles. The selected tab has a solid fill, a full accent outline and a
thicker line along its bottom edge or at the leading edge in a sidebar.
Unselected tabs use darker translucent fills. The inset keyboard focus ring
remains visible alongside the selection outline. Both renderers use static
geometry. [Token catalogue](Tokens.md)
