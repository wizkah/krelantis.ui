pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

ListView {
    id: view

    required property Theme theme
    property string textRole: ""
    property string detailRole: ""
    property string emptyText: qsTr("No items")
    signal activated(int index)

    implicitWidth: 280
    implicitHeight: 160
    clip: true
    activeFocusOnTab: count > 0
    interactive: enabled
    keyNavigationEnabled: enabled
    boundsBehavior: Flickable.StopAtBounds
    highlightMoveDuration: 0
    reuseItems: true

    Accessible.role: Accessible.List
    Accessible.focusable: activeFocusOnTab && enabled

    Keys.onPressed: event => {
        if (view.count === 0 || (event.modifiers & ~Qt.KeypadModifier) !== Qt.NoModifier)
            return

        switch (event.key) {
        case Qt.Key_Home:
            view.currentIndex = 0
            break
        case Qt.Key_End:
            view.currentIndex = view.count - 1
            break
        case Qt.Key_Enter:
        case Qt.Key_Return:
            if (view.currentItem && !event.isAutoRepeat)
                view.activated(view.currentIndex)
            break
        default:
            return
        }
        event.accepted = true
    }

    Rectangle {
        parent: view
        anchors.fill: parent
        z: -1
        color: view.enabled ? view.theme.background : view.theme.disabledSurface
    }

    Rectangle {
        parent: view
        anchors.fill: parent
        z: 1
        color: "transparent"
        border.width: 1
        border.color: view.enabled ? view.theme.fieldBorder : view.theme.disabledBorder

        FocusRing {
            theme: view.theme
            anchors.margins: 0
            visible: view.activeFocus && view.enabled
        }
    }

    Text {
        parent: view
        anchors.centerIn: parent
        width: Math.max(0, view.width - 2 * view.theme.spacing)
        visible: view.count === 0
        text: view.emptyText
        font.family: view.theme.fontFamily
        font.pixelSize: view.theme.fontSize
        color: view.enabled ? view.theme.textSecondary : view.theme.disabledText
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
    }

    Controls.ScrollBar.vertical: Controls.ScrollBar {
        id: scrollBar

        width: 8
        padding: 2
        policy: Controls.ScrollBar.AsNeeded
        visible: size < 1
        contentItem: Rectangle {
            radius: width / 2
            color: scrollBar.pressed ? view.theme.accent : view.theme.textSecondary
        }
    }

    delegate: Controls.ItemDelegate {
        id: row

        required property int index
        required property var model

        function roleText(role: string): string {
            const value = role ? row.model[role] ?? row.model.modelData?.[role] : row.model.modelData
            return value === undefined || value === null ? "" : String(value)
        }

        text: roleText(view.textRole)
        highlighted: ListView.isCurrentItem
        focusPolicy: Qt.NoFocus
        hoverEnabled: true
        padding: view.theme.spacing
        width: Math.max(0, view.width - (scrollBar.visible ? scrollBar.width : 0))
        implicitHeight: Math.max(30, view.theme.minimumTargetSize, implicitContentHeight + topPadding + bottomPadding)
        height: implicitHeight

        Accessible.role: Accessible.ListItem
        Accessible.name: text
        Accessible.description: detail.text
        Accessible.selectable: true
        Accessible.selected: highlighted
        Accessible.onPressAction: row.select()

        function select() {
            if (!row.enabled)
                return
            view.currentIndex = row.index
            view.forceActiveFocus(Qt.MouseFocusReason)
        }

        onClicked: row.select()
        onDoubleClicked: {
            row.select()
            view.activated(row.index)
        }

        contentItem: Item {
            implicitHeight: Math.max(label.implicitHeight, detail.implicitHeight)

            Text {
                id: label

                anchors.left: parent.left
                anchors.right: detail.left
                anchors.rightMargin: detail.visible ? view.theme.spacing : 0
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                text: row.text
                font.family: view.theme.fontFamily
                font.pixelSize: view.theme.fontSize
                font.weight: row.highlighted ? Font.DemiBold : Font.Normal
                color: row.enabled ? view.theme.text : view.theme.disabledText
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                Accessible.ignored: true
            }

            Text {
                id: detail

                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: visible ? Math.min(implicitWidth, parent.width * 0.4) : 0
                visible: text.length > 0
                text: view.detailRole ? row.roleText(view.detailRole) : ""
                font.family: view.theme.fontFamily
                font.pixelSize: view.theme.fontSize
                color: row.enabled ? view.theme.textSecondary : view.theme.disabledText
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                Accessible.ignored: true
            }
        }

        background: Rectangle {
            color: {
                if (!row.enabled)
                    return "transparent"
                if (row.highlighted)
                    return view.theme.listSelectedFill
                return row.hovered ? view.theme.surface : "transparent"
            }
            border.width: row.highlighted && row.enabled ? 1 : 0
            border.color: view.theme.accent

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: view.theme.listDivider
                visible: row.enabled && !row.highlighted
            }

            Rectangle {
                height: parent.height
                // Leave the selection mark visible inside the list's focus frame.
                width: view.activeFocus ? 5 : 3
                color: view.theme.accent
                visible: row.highlighted && row.enabled
            }
        }
    }
}
