import QtQuick
import QtQuick.Templates as Controls
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    id: test

    name: "SymbolsAndTouch"
    when: windowShown
    visible: true
    width: 600
    height: 480

    Ui.Theme { id: compact }
    Ui.Theme { id: touch; local: ({ minimumTargetSize: 44 }) }

    Component { id: buttonComponent; Ui.UiButton { theme: compact } }
    Component { id: toggleComponent; Ui.UiToggleButton { theme: compact; text: "Toggle" } }
    Component { id: fieldComponent; Ui.UiTextField { theme: compact } }
    Component { id: hotkeyComponent; Ui.UiHotkeyField { theme: compact } }
    Component { id: selectComponent; Ui.UiSelect { theme: compact; model: ["One"] } }
    Component { id: switchComponent; Ui.UiSwitch { theme: compact; text: "Switch" } }
    Component { id: sliderComponent; Ui.UiSlider { theme: compact } }
    Component { id: tabsComponent; Ui.UiTabBar { theme: compact; model: ["One", "Two"] } }
    Component { id: symbolComponent; Ui.UiSymbol { theme: compact } }

    Rectangle {
        id: canvas

        anchors.fill: parent
        color: compact.background
    }

    function create(component, properties) {
        const item = createTemporaryObject(component, canvas, properties ?? {})
        verify(item)
        return item
    }

    function test_target_size_data() {
        return [
            { tag: "button", component: buttonComponent, compact: 30 },
            { tag: "toggle", component: toggleComponent, compact: 30 },
            { tag: "text field", component: fieldComponent, compact: 34 },
            { tag: "hotkey", component: hotkeyComponent, compact: 34 },
            { tag: "select", component: selectComponent, compact: 34 },
            { tag: "switch", component: switchComponent, compact: 26 },
            { tag: "slider", component: sliderComponent, compact: 28 },
            { tag: "tabs", component: tabsComponent, compact: 30 }
        ]
    }

    function test_target_size(data) {
        const item = create(data.component)
        tryCompare(item, "implicitHeight", data.compact)
        item.theme = touch
        tryCompare(item, "implicitHeight", 44)
    }

    // Counts pixels that differ from the background.
    function painted(area) {
        const image = grabImage(canvas)
        const blank = String(image.pixel(canvas.width - 1, canvas.height - 1))
        let count = 0
        for (let y = 0; y < area.height; ++y)
            for (let x = 0; x < area.width; ++x)
                if (String(image.pixel(area.x + x, area.y + y)) !== blank)
                    ++count
        return count
    }

    function test_every_symbol_draws_inside_its_bounds() {
        const names = create(symbolComponent).names
        for (const [index, name] of names.entries())
            create(symbolComponent, { name, x: 20 + index % 10 * 50, y: 20 + Math.floor(index / 10) * 50 })
        const image = grabImage(canvas)
        const blank = String(image.pixel(canvas.width - 1, canvas.height - 1))
        for (const [index, name] of names.entries()) {
            const left = 20 + index % 10 * 50
            const top = 20 + Math.floor(index / 10) * 50
            let inside = 0
            for (let offset = 0; offset < 24 * 24; ++offset)
                inside += String(image.pixel(left + offset % 24, top + Math.floor(offset / 24))) !== blank ? 1 : 0
            verify(inside > 5, name + " paints " + inside + " pixels")
            for (let step = -1; step <= 24; ++step) {
                for (const [x, y] of [[step, -1], [step, 24], [-1, step], [24, step]])
                    compare(String(image.pixel(left + x, top + y)), blank, name + " stays inside")
            }
        }
    }

    function test_unknown_and_host_symbols() {
        const symbol = create(symbolComponent, { name: "constructor", x: 20, y: 20 })
        verify(!symbol.valid)
        compare(painted(symbol), 0)
        symbol.path = "M4 12h16"
        verify(symbol.valid)
        verify(painted(symbol) > 5)
        compare(consumerTest.accessibleMetadata(symbol).name ?? "", "")
        symbol.description = "Kettle"
        compare(consumerTest.accessibleMetadata(symbol).name, "Kettle")
    }

    function test_button_placement() {
        const plain = create(buttonComponent, { text: "Search" })
        const width = plain.implicitWidth
        const height = plain.implicitHeight
        plain.symbol = "unknown"
        compare(plain.implicitWidth, width)
        plain.symbol = "search"
        verify(plain.implicitWidth > width)
        compare(plain.implicitHeight, height)
        plain.display = Controls.AbstractButton.TextUnderIcon
        verify(plain.implicitHeight > height)
        plain.display = Controls.AbstractButton.TextOnly
        compare(plain.implicitWidth, width)
        plain.display = Controls.AbstractButton.IconOnly
        compare(plain.implicitWidth, plain.implicitHeight)
        compare(consumerTest.accessibleMetadata(plain).name, "Search")
        plain.theme = touch
        compare(plain.implicitWidth, 44)
    }

    function test_symbol_stays_beside_the_label() {
        const button = create(buttonComponent, { text: "A long label that is elided", symbol: "search", width: 120 })
        const label = button.contentItem
        const glyph = label.children[0]
        verify(glyph.visible)
        verify(label.truncated)
        verify(glyph.x >= 0 && glyph.x + glyph.width <= label.leftPadding)
        button.LayoutMirroring.enabled = true
        tryVerify(() => glyph.x >= label.width - label.rightPadding && glyph.x + glyph.width <= label.width)
    }

    // Hosts rely on this to show untrusted labels literally.
    function test_label_remains_a_text_item() {
        const button = create(buttonComponent, { text: "<b>x</b>" })
        button.contentItem.textFormat = Text.PlainText
        compare(button.contentItem.textFormat, Text.PlainText)
        compare(button.contentItem.text, "<b>x</b>")
    }

    function test_chamfered_corners() {
        const button = create(buttonComponent, { text: "Run", x: 20, y: 20, chamfered: true })
        const right = button.x + button.width - 2
        const bottom = button.y + button.height - 2
        let image = grabImage(canvas)
        compare(image.pixel(21, 21), compact.background)
        compare(image.pixel(right, bottom), compact.background)
        compare(image.pixel(right - 3, 24), compact.buttonFill)
        button.chamfered = false
        image = grabImage(canvas)
        verify(!Qt.colorEqual(image.pixel(21, 21), compact.background))
    }

    function test_filled_navigation() {
        const tabs = create(tabsComponent, {
            theme: touch, width: 390, fill: true, display: Controls.AbstractButton.TextUnderIcon,
            model: [{ label: "Today", symbol: "home" }, { label: "Plan", symbol: "calendar" }, { label: "Log", symbolPath: "M4 12h16" }]
        })
        for (let index = 0; index < 3; ++index) {
            compare(tabs.itemAt(index).width, 130)
            verify(tabs.itemAt(index).height >= 44)
        }
        mouseClick(tabs.itemAt(2))
        compare(tabs.currentIndex, 2)
        tabs.width = 100
        tryCompare(tabs.itemAt(0), "width", tabs.itemAt(0).implicitWidth)
        tabs.width = undefined
        tryCompare(tabs, "width", tabs.entriesWidth)
    }

    function test_teal_family() {
        compact.family = "teal"
        compare(compact.accent.toString(), "#7fd7cc")
        compare(compact.minimumTargetSize, 0)
        compact.family = "blue"
        compare(compact.accent.toString(), "#7fa9ff")
    }
}
