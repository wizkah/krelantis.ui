import QtQuick
import "Tokens.js" as Tokens

QtObject {
    property string family: "blue"
    property EffectSettings effects: null
    // Replace the object to notify bindings after changing an override.
    property var application: ({})
    property var local: ({})
    function value(key) { return Tokens.resolve(key, local, application, family) }
    readonly property color background: value("background")
    readonly property color surface: value("surface")
    readonly property color fieldSurface: value("fieldSurface")
    readonly property color fieldBorder: value("fieldBorder")
    readonly property color signalBackground: value("signalBackground")
    readonly property color signalBorder: value("signalBorder")
    readonly property color signalBars: value("signalBars")
    readonly property color disabledBorder: value("disabledBorder")
    readonly property color buttonText: value("buttonText")
    readonly property color buttonPrimaryText: value("buttonPrimaryText")
    readonly property color buttonFill: value("buttonFill")
    readonly property color buttonHover: value("buttonHover")
    readonly property color buttonPressed: value("buttonPressed")
    readonly property color buttonBorder: value("buttonBorder")
    readonly property color buttonPrimary: value("buttonPrimary")
    readonly property color buttonPrimaryHover: value("buttonPrimaryHover")
    readonly property color switchUncheckedFill: value("switchUncheckedFill")
    readonly property color switchUncheckedBorder: value("switchUncheckedBorder")
    readonly property color switchUncheckedThumb: value("switchUncheckedThumb")
    readonly property color switchCheckedFill: value("switchCheckedFill")
    readonly property color switchCheckedThumb: value("switchCheckedThumb")
    readonly property color switchCheckedMark: value("switchCheckedMark")
    readonly property color tabFill: value("tabFill")
    readonly property color tabHover: value("tabHover")
    readonly property color tabHoverText: value("tabHoverText")
    readonly property color tabSelectedFill: value("tabSelectedFill")
    readonly property color tabSelectedText: value("tabSelectedText")
    readonly property color listDivider: value("listDivider")
    readonly property color listSelectedFill: value("listSelectedFill")
    readonly property color panelSurface: value("panelSurface")
    readonly property color panelBorder: value("panelBorder")
    readonly property color text: value("text")
    readonly property color readoutText: value("readoutText") ?? text
    readonly property color textSecondary: value("textSecondary")
    readonly property color disabledText: value("disabledText")
    readonly property color disabledSurface: value("disabledSurface")
    readonly property color accent: value("accent")
    readonly property color focus: value("focus")
    readonly property color success: value("success")
    readonly property color warning: value("warning")
    readonly property color error: value("error")
    readonly property color info: value("info")
    readonly property string fontFamily: value("fontFamily")
    readonly property string displayFontFamily: value("displayFontFamily")
    readonly property string monoFontFamily: value("monoFontFamily")
    readonly property real fontSize: value("fontSize")
    readonly property real spacing: value("spacing")
    readonly property real radius: value("radius")
    // Smallest height of interactive controls. Zero keeps the compact desktop sizes; touch hosts use 44 or more.
    readonly property real minimumTargetSize: value("minimumTargetSize")
    readonly property int motionDuration: value("motionDuration")
    readonly property int progressSweepDuration: {
        const requested = Math.round(value("progressSweepDuration"))
        return requested > 0 && Number.isFinite(requested) ? Math.min(requested, 2147483647)
                                                            : Tokens.defaults.progressSweepDuration
    }
}
