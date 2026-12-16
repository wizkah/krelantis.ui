pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

// A popup list of commands, for example the context menu of a launcher entry. Fill it with UiMenuItem entries;
// Up, Down, Enter and Escape follow the standard menu behaviour.
Controls.Menu {
    id: menu

    required property Theme theme

    // The entries are measured directly: a ListView creates its rows lazily and would underestimate the height.
    readonly property real entriesHeight: {
        let total = 0
        for (let i = 0; i < count; ++i)
            total += itemAt(i).implicitHeight
        return total
    }
    readonly property real entriesWidth: {
        let widest = 0
        for (let i = 0; i < count; ++i)
            widest = Math.max(widest, itemAt(i).implicitWidth)
        return widest
    }

    // Entries reserve room for the check mark only when some entry of the menu can be checked.
    readonly property bool hasCheckableEntry: {
        for (let i = 0; i < count; ++i) {
            if ((itemAt(i) as Controls.MenuItem)?.checkable)
                return true
        }
        return false
    }

    implicitWidth: Math.max(160, entriesWidth + leftPadding + rightPadding)
    implicitHeight: Math.min(entriesHeight + topPadding + bottomPadding,
                             Math.max(0, (Window.height || Infinity) - topMargin - bottomMargin))
    padding: 1
    margins: 6
    overlap: 1
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize

    contentItem: ListView {
        implicitHeight: menu.entriesHeight
        implicitWidth: menu.entriesWidth
        model: menu.contentModel
        currentIndex: menu.currentIndex
        clip: true
        interactive: contentHeight > height
        highlightMoveDuration: 0
        boundsBehavior: Flickable.StopAtBounds
        Accessible.role: Accessible.PopupMenu
        Accessible.name: menu.title
    }

    background: Rectangle {
        implicitWidth: 160
        color: menu.theme.surface
        border.color: menu.theme.fieldBorder
        radius: menu.theme.radius
    }
}
