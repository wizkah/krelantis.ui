pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

Controls.Container {
    id: control

    required property Theme theme
    property alias model: tabs.model
    property int orientation: Qt.Horizontal

    implicitWidth: orientation === Qt.Vertical ? 160 : view.contentWidth
    implicitHeight: orientation === Qt.Vertical ? view.contentHeight : (count > 0 ? itemAt(0).implicitHeight : 30)
    focusPolicy: count > 0 ? Qt.TabFocus : Qt.NoFocus

    Accessible.role: Accessible.PageTabList

    function selectEnabled(start: int, step: int) {
        for (let index = start; index >= 0 && index < count; index += step) {
            if (itemAt(index).enabled) {
                setCurrentIndex(index)
                return
            }
        }
    }

    Keys.onPressed: event => {
        if (event.modifiers !== Qt.NoModifier)
            return

        const vertical = control.orientation === Qt.Vertical
        const nextKey = vertical ? Qt.Key_Down : control.mirrored ? Qt.Key_Left : Qt.Key_Right
        const previousKey = vertical ? Qt.Key_Up : control.mirrored ? Qt.Key_Right : Qt.Key_Left
        if (event.key === nextKey)
            control.selectEnabled(control.currentIndex + 1, 1)
        else if (event.key === previousKey)
            control.selectEnabled(control.currentIndex < 0 ? control.count - 1 : control.currentIndex - 1, -1)
        else if (event.key === Qt.Key_Home)
            control.selectEnabled(0, 1)
        else if (event.key === Qt.Key_End)
            control.selectEnabled(control.count - 1, -1)
        else
            return

        event.accepted = true
    }

    background: FocusRing {
        theme: control.theme
        visible: control.visualFocus && !control.currentItem
    }

    contentItem: ListView {
        id: view

        model: control.contentModel
        currentIndex: control.currentIndex
        orientation: control.orientation === Qt.Vertical ? ListView.Vertical : ListView.Horizontal
        layoutDirection: control.mirrored ? Qt.RightToLeft : Qt.LeftToRight
        keyNavigationEnabled: false
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.AutoFlickIfNeeded
        highlightMoveDuration: 0
    }

    Repeater {
        id: tabs

        model: []

        Controls.ItemDelegate {
            id: tab

            required property int index
            required property var modelData

            text: typeof modelData === "string" ? modelData : modelData.label
            enabled: typeof modelData === "string" || modelData.enabled !== false
            highlighted: control.currentIndex === index
            focusPolicy: Qt.NoFocus
            hoverEnabled: true
            width: control.orientation === Qt.Vertical ? control.availableWidth : implicitWidth
            height: implicitHeight
            horizontalPadding: 12
            implicitWidth: Math.max(64, implicitContentWidth + leftPadding + rightPadding)
            implicitHeight: Math.max(30, implicitContentHeight + 10)

            Accessible.role: Accessible.PageTab
            Accessible.name: text
            Accessible.selectable: true
            Accessible.selected: highlighted

            onClicked: {
                control.setCurrentIndex(index)
                control.forceActiveFocus(Qt.MouseFocusReason)
            }

            contentItem: Text {
                text: tab.text
                color: {
                    if (!tab.enabled)
                        return control.theme.disabledText
                    if (tab.highlighted)
                        return control.theme.tabSelectedText
                    return tab.hovered ? control.theme.tabHoverText : control.theme.textSecondary
                }
                font.family: control.theme.fontFamily
                font.pixelSize: control.theme.fontSize
                font.weight: Font.DemiBold
                font.capitalization: Font.AllUppercase
                font.letterSpacing: 1.2
                horizontalAlignment: {
                    if (control.orientation === Qt.Horizontal)
                        return Text.AlignHCenter
                    return control.mirrored ? Text.AlignRight : Text.AlignLeft
                }
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                Accessible.ignored: true
            }

            background: Rectangle {
                color: {
                    if (!tab.enabled)
                        return control.theme.disabledSurface
                    if (tab.highlighted)
                        return control.theme.tabSelectedFill
                    return tab.hovered ? control.theme.tabHover : control.theme.tabFill
                }
                border.width: 1
                border.color: {
                    if (!tab.enabled)
                        return control.theme.disabledBorder
                    return tab.highlighted ? control.theme.accent : control.theme.tabSelectedFill
                }

                Rectangle {
                    width: control.orientation === Qt.Vertical ? 2 : parent.width
                    height: control.orientation === Qt.Vertical ? parent.height : 2
                    x: control.orientation === Qt.Vertical && control.mirrored ? parent.width - width : 0
                    anchors.bottom: parent.bottom
                    color: tab.enabled ? control.theme.accent : control.theme.disabledText
                    visible: tab.highlighted
                }

                FocusRing {
                    theme: control.theme
                    anchors.margins: 3
                    visible: tab.highlighted && control.visualFocus
                }
            }
        }
    }
}
