import QtQuick
import QtTest
import krelantis.ui 1.0 as Ui

TestCase {
    name: "IconAndHotkey"
    when: windowShown
    visible: true
    width: 400
    height: 260

    Ui.Theme { id: theme }

    Rectangle {
        id: scene
        anchors.fill: parent
        color: theme.surface

        Ui.UiIcon {
            id: icon
            x: 20
            y: 20
            width: 48
            height: 48
            theme: theme
            name: "Mail"
        }

        Ui.UiButton {
            id: before
            x: 100
            y: 20
            theme: theme
            text: "Before"
        }

        Ui.UiHotkeyField {
            id: field
            x: 20
            y: 100
            width: 220
            theme: theme
            Accessible.name: "Hotkey"
        }
    }

    SignalSpy { id: acceptedSpy; target: field; signalName: "accepted" }
    SignalSpy { id: clearedSpy; target: field; signalName: "cleared" }

    function init() {
        theme.family = "blue"
        icon.source = ""
        icon.name = "Mail"
        icon.family = ""
        icon.unavailable = false
        field.sequence = ""
        field.errorText = ""
        field.stopRecording()
        acceptedSpy.clear()
        clearedSpy.clear()
        before.forceActiveFocus()
    }

    function test_icon_family_is_stable_for_a_name() {
        compare(icon.familyFor("Mail"), icon.familyFor("Mail"))
        verify(icon.families.indexOf(icon.familyFor("Mail")) >= 0)
        const used = new Set(["Mail", "Notes", "Calendar", "Photos", "Sketchbook", "Terminal"]
                             .map(n => icon.familyFor(n)))
        verify(used.size > 1)
    }

    function test_explicit_family_overrides_the_derived_one() {
        icon.family = "amber"
        compare(icon.resolvedFamily, "amber")
        icon.family = ""
        compare(icon.resolvedFamily, icon.familyFor("Mail"))
    }

    function test_generated_icon_shows_the_initial() {
        verify(!icon.showsImage)
        compare(icon.initial, "M")
        icon.name = "  sketchbook"
        compare(icon.initial, "S")
        icon.name = ""
        compare(icon.initial, "?")
    }

    function test_unavailable_icon_adds_a_slash() {
        const available = grabImage(scene)
        icon.unavailable = true
        compare(icon.Accessible.description, "Unavailable")
        tryVerify(() => {
            const slashed = grabImage(scene)
            // The slash crosses the icon's centre, which the plain generated icon leaves empty.
            return slashed.pixel(44, 44) !== available.pixel(44, 44)
        })
    }

    function test_interpret_accepts_modified_keys() {
        compare(field.interpret(Qt.Key_Space, Qt.ControlModifier | Qt.AltModifier).sequence, "Ctrl+Alt+Space")
        compare(field.interpret(Qt.Key_K, Qt.ControlModifier | Qt.ShiftModifier).sequence, "Ctrl+Shift+K")
        compare(field.interpret(Qt.Key_F9, Qt.NoModifier).action, "accept")
        compare(field.interpret(Qt.Key_F9, Qt.NoModifier).sequence, "F9")
        compare(field.interpret(Qt.Key_Comma, Qt.MetaModifier).sequence, "Meta+,")
    }

    function test_interpret_refuses_or_ignores_unusable_input() {
        compare(field.interpret(Qt.Key_Control, Qt.ControlModifier).action, "ignore")
        compare(field.interpret(Qt.Key_A, Qt.NoModifier).action, "refuse")
        compare(field.interpret(Qt.Key_A, Qt.ShiftModifier).action, "refuse")
        compare(field.interpret(Qt.Key_Escape, Qt.NoModifier).action, "cancel")
        compare(field.interpret(Qt.Key_Backspace, Qt.NoModifier).action, "clear")
        compare(field.interpret(Qt.Key_Delete, Qt.ControlModifier).action, "accept")
    }

    function test_recording_a_combination_with_the_keyboard() {
        field.forceActiveFocus()
        keyClick(Qt.Key_Return)
        verify(field.recording)
        keyClick(Qt.Key_Space, Qt.ControlModifier | Qt.AltModifier)
        compare(acceptedSpy.count, 1)
        compare(field.sequence, "Ctrl+Alt+Space")
        verify(!field.recording)
    }

    function test_recording_started_by_a_click() {
        mouseClick(field)
        verify(field.recording)
        keyClick(Qt.Key_Escape)
        verify(!field.recording)
        compare(acceptedSpy.count, 0)
    }

    function test_unmodified_key_is_refused_with_a_reason() {
        field.forceActiveFocus()
        keyClick(Qt.Key_Return)
        keyClick(Qt.Key_A)
        verify(field.recording)
        compare(acceptedSpy.count, 0)
        compare(field.refusal, "Add Ctrl, Alt or Meta")
    }

    function test_backspace_clears_the_hotkey() {
        field.sequence = "Ctrl+Alt+Space"
        field.forceActiveFocus()
        keyClick(Qt.Key_Return)
        keyClick(Qt.Key_Backspace)
        compare(field.sequence, "")
        compare(clearedSpy.count, 1)
    }

    function test_losing_focus_stops_recording() {
        field.forceActiveFocus()
        keyClick(Qt.Key_Return)
        verify(field.recording)
        before.forceActiveFocus()
        tryVerify(() => !field.recording)
    }

    function test_error_text_is_exposed_to_assistive_technology() {
        field.errorText = "Taken"
        compare(field.Accessible.description, "Taken")
    }
}
