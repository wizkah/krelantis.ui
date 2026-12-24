# krelantis::ui

![Gallery page with panels, switches and sliders](docs/testing/reference/character-violet-settings-windows-d3d11.png)

UI component library and design system for Krelantis applications built with Qt Quick. The Gallery has separate pages for buttons, text fields, selection, switches, navigation, lists, panels, dialogs, status indicators, key-value pairs, sliders, progress bars, measurement instruments and shared effects. Pick one of seven colour families, including Neutral, in the sidebar to apply it to every page.

**Status:** early development (0.1.0). The API may change between versions.
The module builds and passes its tests with Qt 6.8.3 on Windows x64 (MSVC 2022),
Linux x64 (GCC, Ubuntu 22.04) and macOS on Apple Silicon. Visual checks and the
Gallery have only been verified on Windows 11; on Linux and macOS they have not
been looked at. Screen reader support and other display scale factors are only
partly checked. The [build workflow](.github/workflows/build.yml) packages the
module for all three platforms. The macOS library is not signed or notarised.

## Build and package on Windows

The reference configuration is Qt 6.8.3 for MSVC 2022 x64, CMake 3.21 or newer, and Ninja. Use an x64 Developer PowerShell for Visual Studio and point `$qt` at the matching shared Qt kit. The build uses Qt Quick Controls for the QML templates and Qt Shader Tools to bake the material shaders into the module.

```powershell
$qt = 'C:/Qt/6.8.3/msvc2022_64'
$env:PATH = "$qt/bin;$env:PATH"
cmake -S . -B build/ui -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_TRY_COMPILE_CONFIGURATION=Release "-DCMAKE_PREFIX_PATH=$qt"
cmake --build build/ui
cmake --build build/ui --target all_qmllint
cmake --install build/ui --prefix "$PWD/dist/gallery-windows"
```

The install step stages the Gallery, module and Qt runtime together. Use a fresh staging directory when switching Qt kits. Start `dist/gallery-windows/bin/krelantis-ui-gallery.exe` to run it.

## Use the QML module in another application

Build with `-DKRELANTIS_UI_BUILD_GALLERY=OFF` for the library alone. Use the same Qt kit and build configuration as the host.

```powershell
cmake --install build/ui --prefix "$PWD/dist/ui-module" --component qml-module
```

Add the resulting `dist/ui-module/qml` directory to the host's QML import paths, for example with `QQmlEngine::addImportPath()`. Deploy the `krelantis/ui` module directory and its metadata alongside the host's own QML imports. The host supplies the matching Qt runtime, including Qt Quick, Qt Quick Layouts, Qt Quick Shapes and Qt Quick Templates.

```qml
import QtQuick
import krelantis.ui 1.0 as Ui

Item {
    Ui.Theme { id: theme; family: "green" }
    Ui.UiButton {
        theme: theme
        text: qsTr("Apply")
        primary: true
        onClicked: console.log("Applied")
    }
}
```

`Theme` exposes the [documented token roles](docs/design/Tokens.md) as read-only properties. Set `family`, and optionally replace the `application` and `local` override objects to change values at runtime. `UiButton` requires a `Theme` instance and exposes the standard Qt Quick button properties and signals, plus `primary` for the filled variant. Tab moves keyboard focus and Space activates an enabled button. The button uses static Qt Quick geometry and text for its default, hover, pressed, disabled and keyboard-focus states.

`UiTextField` is a single-line Qt Quick text field styled by a required `Theme` instance. It preserves the standard editing and acceptance signals. Set `Accessible.name` to the field's label, use `placeholderText` for an input hint, and set `errorText` to a host-provided validation message. [Text field API and usage](docs/design/UiTextField.md)

`UiSelect` presents a single choice in a drop-down list. `UiSwitch` changes a
Boolean setting with the keyboard, mouse or by dragging the thumb. Both use a
required `Theme` instance. [Selection and switch API and usage](docs/design/Selection.md)

`UiWaveform` draws a live waveform from samples between -1 and 1, and
`UiSpectrum` draws one bar for each value between 0 and 1. Both require a
`Theme` instance and a `label`.

`UiToggleButton` is a button that stays on or off, for a single mode that
stands on its own in a toolbar or over content. It has the `checked` property
and `toggled` signal of a Qt Quick button and requires a `Theme` instance.

`UiTabBar` displays a single page selection as horizontal tabs or vertical
side navigation. Bind the host's page content to its `currentIndex`.
[Navigation API and usage](docs/design/UiTabBar.md)

`UiListView` provides a scrollable list with single selection and optional
detail text. It loads and reuses rows through Qt Quick ListView.
[List API and usage](docs/design/UiListView.md)

`UiPanel` groups content in a themed surface with an optional heading and
header actions. [Panel API and usage](docs/design/UiPanel.md)

`UiTitle` styles page and section headings with optional supporting text
and a decorative glyph. [Title API and usage](docs/design/UiTitle.md)

`UiDialog` presents themed modal content with keyboard focus and explicit
acceptance or rejection. [Dialog API and usage](docs/design/UiDialog.md)

`UiStatusIndicator` pairs a severity symbol with a label. `UiKeyValue`
keeps a label and its live value together in stacked and inline layouts.
[Status and key-value API and usage](docs/design/Status-and-key-value.md)

`UiStatusLed` marks a state with a shape that does not rely on colour. `UiMenu` shows a keyboard-operable popup of commands.
[Presence marker and menu API and usage](docs/design/Led-and-menu.md)

`UiToolTip` shows a short hint beside a control while the pointer rests on it.
[Tooltip API and usage](docs/design/UiToolTip.md)

`UiIcon` shows an item icon sharply at any scale, with a generated fallback. `UiHotkeyField` records a hotkey combination.
[Icon and hotkey field API and usage](docs/design/Icon-and-hotkey.md)

`UiSymbol` draws a single-colour outline symbol from a built-in set or from the
host's path data. Buttons and tabs can show one beside or above their label.
Set `minimumTargetSize` in the theme for touch-sized controls.
[Symbol, button and touch size usage](docs/design/Symbols-and-touch.md)

`UiSlider` selects a value within a range. `UiProgressBar` displays
determinate progress and slows the indeterminate sweep in reduced-motion mode.
[Slider and progress API and usage](docs/design/Slider-and-progress.md)

`UiVuMeter`, `UiCompass`, `UiChart`, `UiReadout` and `UiSegmentMeter` display
measured values. [Instrument API and usage](docs/design/Instruments.md)

Share an `EffectSettings` instance across themes to apply the host's effect
profile and Reduced Motion preference. [Effect settings and materials](docs/design/Effects.md)

## Verify the installed module

Configure the test host as its own CMake project. It uses Qt Quick Test and the installed import directory.

```powershell
cmake -S tests -B build/ui-consumer -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_TRY_COMPILE_CONFIGURATION=Release "-DCMAKE_PREFIX_PATH=$qt" "-DKRELANTIS_UI_IMPORT_PATH=$PWD/dist/ui-module/qml"
cmake --build build/ui-consumer
ctest --test-dir build/ui-consumer --output-on-failure
```

The test host writes `consumer-default.txt` and `consumer-software.txt` to its build directory.

Run the Gallery's page and wheel regression tests with the same Qt kit and
staged import root. Repeat with `QT_QUICK_BACKEND=software` to check the
software renderer.

```powershell
& "$qt/bin/qmltestrunner.exe" -input gallery/tests -import "$PWD/dist/ui-module/qml" -o "$PWD/build/gallery-test.txt,txt"
```

- [Architecture](docs/architecture/Architecture.md)
- [Architecture decisions](docs/architecture/adr/)
- [Clean Code](docs/development/Clean-Code.md)
- [Gallery verification and reference images](docs/testing/Gallery.md)
- [Changelog](CHANGELOG.md)

## License

krelantis::ui is licensed under the [MIT License](LICENSE). It requires Qt 6,
which is licensed separately (LGPLv3, GPL or commercial). See the
[third-party notices](THIRD-PARTY-NOTICES.md).
