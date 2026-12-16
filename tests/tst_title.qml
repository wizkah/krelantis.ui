import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "Title"
    when: windowShown
    visible: true
    width: 400
    height: 160

    Ui.Theme { id: theme }

    Ui.UiTitle {
        id: heading
        theme: theme
        x: 16
        y: 16
        text: "Workspace"
        subtitle: "Local"
    }

    function init() {
        heading.variant = Ui.UiTitle.Page
        heading.text = "Workspace"
        heading.subtitle = "Local"
        heading.glyph = ""
    }

    function test_variants_and_optional_glyph() {
        compare(heading.variant, Ui.UiTitle.Page)
        const pageWidth = heading.implicitWidth
        const pageHeight = heading.implicitHeight
        heading.variant = Ui.UiTitle.Section
        tryVerify(() => heading.implicitWidth < pageWidth && heading.implicitHeight < pageHeight)
        const sectionWidth = heading.implicitWidth
        heading.glyph = "◉"
        tryVerify(() => heading.implicitWidth > sectionWidth)
        heading.glyph = ""
        tryCompare(heading, "implicitWidth", sectionWidth)
    }

    function test_accessible_heading() {
        const metadata = consumerTest.accessibleMetadata(heading)
        compare(metadata.role, Accessible.Heading)
        compare(metadata.name, "Workspace")
        compare(metadata.description, "Local")
        heading.text = ""
        compare(consumerTest.accessibleMetadata(heading).name, "Local")
        heading.subtitle = ""
        verify(heading.Accessible.ignored)
    }
}
