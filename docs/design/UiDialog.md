# Dialog

`UiDialog` presents a short modal interaction in the centre of its host
window. It follows the host width, with 16 logical pixels of horizontal
margin on each side when space is limited. Use a single item or layout
sized within the dialog's content area. Long forms should supply their
own scrolling.

| API | Use |
|---|---|
| `theme: Theme` | Required theme for the surface, outline, heading and spacing. Pass it to child controls as needed. |
| `title: string` | Visible heading and accessible name. Give each dialog a descriptive title. |
| `subtitle: string` | Optional supporting line and accessible description. An empty value takes up no space. |
| `backdropSource: Item` | Optional scene item for refraction in the Cinematic profile. See [Effect settings and materials](Effects.md) for placement. |
| `open()`, `accept()`, `reject()` | Open the dialog or dismiss it with an explicit result. Use themed buttons in the content or a custom footer. |
| `accepted`, `rejected` | Handle the result in the host. Escape rejects by default. |

Qt moves focus into the modal dialog and keeps Tab and Shift+Tab inside
it. Use `onOpened` to focus the intended first control, such as Cancel in
a confirmation. Qt restores the previous focus on close. When accepting
changes which controls are available, use `onClosed` to choose an enabled
destination. Pointer input outside the dialog is blocked and leaves it open.

The dialog shares the chamfered [panel frame](UiPanel.md), which uses
`panelSurface`, `panelBorder` and `accent`. An accent divider spans the
content width below the [section title](UiTitle.md). The overlay dims the
host with `background` at 60% opacity. The default frame and overlay
render statically on both the default and Qt Quick software backends.
The [shared material](Effects.md) can add effects behind the content.

```qml
import QtQuick
import QtQuick.Layouts
import krelantis.ui 1.0 as Ui

Item {
    Ui.Theme { id: theme }

    Ui.UiButton {
        theme: theme
        text: qsTr("Apply preferences…")
        onClicked: confirmation.open()
    }

    Ui.UiDialog {
        id: confirmation
        theme: theme
        title: qsTr("Apply preferences?")
        onOpened: cancel.forceActiveFocus(Qt.TabFocusReason)
        onAccepted: console.log("Preferences applied")

        RowLayout {
            Ui.UiButton {
                id: cancel
                theme: confirmation.theme
                text: qsTr("Cancel")
                onClicked: confirmation.reject()
            }

            Ui.UiButton {
                theme: confirmation.theme
                text: qsTr("Apply")
                primary: true
                onClicked: confirmation.accept()
            }
        }
    }
}
```
