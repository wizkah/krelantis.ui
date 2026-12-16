pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as Controls

Controls.Pane {
    id: panel

    required property Theme theme
    property string title: ""
    property string subtitle: ""
    property string glyph: ""
    property real headerHeight: -1
    property Item backdropSource: null
    property alias headerTools: tools.data

    padding: 2 * theme.spacing
    topPadding: headerHeight >= 0 ? headerHeight + 10
        : header.implicitHeight > 0 ? header.y + header.implicitHeight + theme.spacing : padding
    implicitWidth: Math.max(implicitContentWidth, header.implicitWidth) + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    focusPolicy: Qt.NoFocus

    Accessible.role: Accessible.Grouping
    Accessible.name: title
    Accessible.description: subtitle

    function triggerSignalEffect(): void {
        frame?.triggerSignalEffect()
    }

    readonly property Translate bodyTranslation: Translate {
        x: frame.contentShift.x
        y: frame.contentShift.y
    }

    function attachBodyTranslation(): void {
        if (contentItem && !contentItem.transform.includes(bodyTranslation))
            contentItem.transform.push(bodyTranslation)
    }

    Component.onCompleted: attachBodyTranslation()
    onContentItemChanged: attachBodyTranslation()

    background: PanelFrame {
        id: frame
        theme: panel.theme
        backdropSource: panel.backdropSource
        backdropOrigin: originInBackdrop()
        depthHeaderHeight: panel.headerHeight >= 0 ? panel.headerHeight : Math.max(0, panel.topPadding - 10)
    }

    ColumnLayout {
        id: header
        readonly property bool hasHeading: panel.title.length > 0 || panel.subtitle.length > 0 || panel.glyph.length > 0

        parent: panel
        x: panel.headerHeight >= 0 ? 14 : panel.leftPadding
        y: 6
        width: panel.headerHeight >= 0 ? panel.width - 28 : panel.availableWidth
        spacing: panel.theme.spacing / 2

        RowLayout {
            Layout.fillWidth: true
            visible: header.hasHeading || tools.children.length > 0
            spacing: panel.theme.spacing

            UiTitle {
                id: heading
                Layout.fillWidth: true
                visible: header.hasHeading
                theme: panel.theme
                variant: UiTitle.Section
                text: panel.title
                subtitle: panel.subtitle
                glyph: panel.glyph
                Accessible.ignored: true
            }

            RowLayout {
                id: tools
                Layout.alignment: Qt.AlignTop
                Layout.topMargin: 3
                visible: children.length > 0
                spacing: panel.theme.spacing
            }
        }

        Item {
            id: divider

            visible: header.hasHeading
            Layout.fillWidth: true
            implicitHeight: 1

            Rectangle {
                y: panel.headerHeight >= 0 ? panel.headerHeight - 1 - header.y - divider.y : 0
                width: Math.min(parent.width, heading.implicitWidth + 40)
                height: 1
                color: panel.enabled ? panel.theme.accent : panel.theme.disabledBorder
            }
        }
    }
}
