pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Templates as Controls

// A field that records a global-hotkey combination. Click it or press Enter or Space, then press the combination.
// Esc cancels, Backspace or Delete clears. A combination needs Ctrl, Alt or Meta, or a function key. The host
// decides whether the combination can be registered and reports the outcome through `errorText`.
Controls.Control {
    id: field

    required property Theme theme
    // The combination as text, for example "Ctrl+Alt+Space". Empty means no hotkey.
    property string sequence
    property string placeholderText: qsTr("No hotkey")
    // Host-provided message, for example when the combination is taken. Shown with a mark, not only in colour.
    property string errorText
    readonly property bool recording: activeFocus && armed
    // Reason the last attempt was refused while recording; cleared by the next key.
    property string refusal

    property bool armed: false

    // Emitted when a combination was recorded; `sequence` already holds it.
    signal accepted(string sequence)
    signal cleared()

    readonly property var modifierKeys: [Qt.Key_Control, Qt.Key_Shift, Qt.Key_Alt, Qt.Key_Meta, Qt.Key_AltGr,
                                         Qt.Key_Super_L, Qt.Key_Super_R, Qt.Key_CapsLock]
    readonly property var namedKeys: ({
        [Qt.Key_Space]: "Space", [Qt.Key_Tab]: "Tab", [Qt.Key_Return]: "Enter", [Qt.Key_Enter]: "Enter",
        [Qt.Key_Left]: "Left", [Qt.Key_Right]: "Right", [Qt.Key_Up]: "Up", [Qt.Key_Down]: "Down",
        [Qt.Key_Home]: "Home", [Qt.Key_End]: "End", [Qt.Key_PageUp]: "PageUp", [Qt.Key_PageDown]: "PageDown",
        [Qt.Key_Insert]: "Insert", [Qt.Key_Delete]: "Delete", [Qt.Key_Backspace]: "Backspace"
    })

    // The key's name, or an empty string for keys that cannot be part of a hotkey.
    function keyName(key) {
        if (key >= Qt.Key_F1 && key <= Qt.Key_F24)
            return "F" + (key - Qt.Key_F1 + 1)
        if (namedKeys[key] !== undefined)
            return namedKeys[key]
        if (key > 0x20 && key < 0x7f)
            return String.fromCharCode(key)
        return ""
    }

    // Decides what a key press means while recording. Returns { action, sequence } where action is one of
    // "ignore" (not a combination yet), "cancel", "clear", "refuse" or "accept".
    function interpret(key, modifiers) {
        if (modifierKeys.indexOf(key) >= 0)
            return { action: "ignore", sequence: "" }
        const bare = (modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier | Qt.ShiftModifier)) === 0
        if (bare && key === Qt.Key_Escape)
            return { action: "cancel", sequence: "" }
        if (bare && (key === Qt.Key_Backspace || key === Qt.Key_Delete))
            return { action: "clear", sequence: "" }
        const name = keyName(key)
        if (name.length === 0)
            return { action: "ignore", sequence: "" }
        const isFunctionKey = key >= Qt.Key_F1 && key <= Qt.Key_F24
        if (!isFunctionKey && (modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) === 0)
            return { action: "refuse", sequence: "" }
        const parts = []
        if (modifiers & Qt.ControlModifier)
            parts.push("Ctrl")
        if (modifiers & Qt.AltModifier)
            parts.push("Alt")
        if (modifiers & Qt.ShiftModifier)
            parts.push("Shift")
        if (modifiers & Qt.MetaModifier)
            parts.push("Meta")
        parts.push(name)
        return { action: "accept", sequence: parts.join("+") }
    }

    function startRecording() {
        refusal = ""
        armed = true
        forceActiveFocus()
    }

    function stopRecording() {
        armed = false
        refusal = ""
    }

    implicitWidth: Math.max(implicitBackgroundWidth, implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight, implicitContentHeight + topPadding + bottomPadding)
    padding: theme.spacing
    rightPadding: padding + (errorMark.visible ? errorMark.implicitWidth + padding : 0)
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    font.family: theme.fontFamily
    font.pixelSize: theme.fontSize

    Accessible.role: Accessible.Button
    Accessible.description: recording ? qsTr("Recording. Press the new key combination.") : errorText
    Accessible.onPressAction: startRecording()

    onActiveFocusChanged: if (!activeFocus) stopRecording()

    Keys.onPressed: event => {
        if (!armed) {
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                startRecording()
                event.accepted = true
            }
            return
        }
        const result = interpret(event.key, event.modifiers)
        // Tab with no modifier keeps its job of moving the focus.
        if (event.key === Qt.Key_Tab && result.action === "refuse") {
            stopRecording()
            return
        }
        event.accepted = true
        switch (result.action) {
        case "cancel":
            stopRecording()
            break
        case "clear":
            sequence = ""
            stopRecording()
            cleared()
            break
        case "refuse":
            refusal = qsTr("Add Ctrl, Alt or Meta")
            break
        case "accept":
            sequence = result.sequence
            stopRecording()
            accepted(result.sequence)
            break
        default:
            break
        }
    }

    TapHandler {
        enabled: field.enabled
        onTapped: field.startRecording()
    }

    contentItem: Text {
        text: {
            if (field.recording)
                return field.refusal.length > 0 ? field.refusal : qsTr("Press keys…")
            return field.sequence.length > 0 ? field.sequence : field.placeholderText
        }
        font.family: field.theme.monoFontFamily
        font.pixelSize: field.font.pixelSize
        color: {
            if (!field.enabled)
                return field.theme.disabledText
            if (field.recording)
                return field.refusal.length > 0 ? field.theme.warning : field.theme.accent
            return field.sequence.length > 0 ? field.theme.text : field.theme.textSecondary
        }
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        Accessible.ignored: true
    }

    Text {
        id: errorMark

        x: field.width - field.padding - width
        anchors.verticalCenter: parent.verticalCenter
        text: "!"
        color: field.theme.error
        font.family: field.font.family
        font.pixelSize: field.font.pixelSize
        font.bold: true
        visible: field.enabled && field.errorText.length > 0
        Accessible.ignored: true
    }

    background: Rectangle {
        implicitWidth: 200
        implicitHeight: Math.max(34, field.theme.minimumTargetSize)
        radius: field.theme.radius
        color: field.enabled ? field.theme.fieldSurface : field.theme.disabledSurface
        border.width: 1
        border.color: {
            if (!field.enabled)
                return field.theme.disabledBorder
            if (errorMark.visible)
                return field.theme.error
            return field.recording || field.hovered ? field.theme.accent : field.theme.fieldBorder
        }

        FocusRing {
            theme: field.theme
            visible: field.enabled && field.visualFocus
        }
    }
}
