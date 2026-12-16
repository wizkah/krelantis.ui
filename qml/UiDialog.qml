pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.Dialog {
    id: dialog

    required property Theme theme
    property string subtitle: ""
    property Item backdropSource: null

    function triggerSignalEffect(): void {
        frame?.triggerSignalEffect()
    }

    parent: Controls.Overlay.overlay
    anchors.centerIn: parent
    popupType: Controls.Popup.Item
    modal: true
    focus: true
    closePolicy: Controls.Popup.CloseOnEscape
    margins: 16
    padding: 2 * theme.spacing
    spacing: theme.spacing

    width: parent ? Math.min(implicitWidth, Math.max(0, parent.width - 2 * margins)) : implicitWidth
    implicitWidth: Math.max(360, implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding,
                            implicitHeaderWidth, implicitFooterWidth)
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
                    + (implicitHeaderHeight > 0 ? implicitHeaderHeight + spacing : 0)
                    + (implicitFooterHeight > 0 ? implicitFooterHeight + spacing : 0)

    background: PanelFrame {
        id: frame

        theme: dialog.theme
        backdropSource: dialog.backdropSource
        backdropOrigin: Qt.point(dialog.x + x - (backdropSource?.x ?? 0),
                                 dialog.y + y - (backdropSource?.y ?? 0))
    }

    Binding {
        target: frame.parent?.Accessible
        property: "name"
        value: dialog.title || dialog.subtitle
    }

    Binding {
        target: frame.parent?.Accessible
        property: "description"
        value: dialog.title ? dialog.subtitle : ""
    }

    header: Item {
        visible: dialog.title.length > 0 || dialog.subtitle.length > 0
        implicitWidth: heading.implicitWidth + dialog.leftPadding + dialog.rightPadding
        implicitHeight: divider.y + divider.height

        UiTitle {
            id: heading
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: dialog.leftPadding
            anchors.rightMargin: dialog.rightPadding
            anchors.topMargin: dialog.topPadding
            theme: dialog.theme
            variant: UiTitle.Section
            text: dialog.title
            subtitle: dialog.subtitle
            Accessible.ignored: true
        }

        Rectangle {
            id: divider

            x: heading.x
            y: heading.y + heading.height + dialog.theme.spacing / 2
            width: heading.width
            height: 1
            color: dialog.enabled ? dialog.theme.accent : dialog.theme.disabledBorder
        }
    }

    Controls.Overlay.modal: Rectangle {
        color: Qt.alpha(dialog.theme.background, 0.6)
    }
}
