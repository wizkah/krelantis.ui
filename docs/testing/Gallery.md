# First Gallery verification

On 7 December 2026, the module and Gallery built on Windows 11 x64 (build 26300) with Qt 6.8.3, MSVC 19.42.34436, CMake 3.29.5 and Ninja. The module-only build succeeded and `all_qmllint` passed for the module and Gallery.

The independent Qt Quick Test host was configured separately against an install containing the plugin and its two metadata files. Both CTest cases passed at 1× scale. They cover theme changes, blue fallback for unknown families, a local focus override, a zero spacing override, sibling isolation, Tab and Shift+Tab navigation, Space activation and skipping a disabled button. The tests sample the rendered focus ring, pressed fill and disabled fill with the default backend and with `QT_QUICK_BACKEND=software`.

Launches with the default and software backends loaded the module and Qt runtime from the install with the Qt kit removed from `PATH`.

## Visual references

Captured the 900 × 480 Gallery content with Qt Quick Test at 1× on the same Windows and Qt versions, using the Gallery QML and staged module. The blue reference shows the initial state on Direct3D 11. The green reference shows the inherited primary button held down with the Qt Quick software renderer. Both show the local amber focus swatch and zero spacing. Activation and the family switch also ran with synthetic pointer input on both backends.

- [Blue family on Direct3D 11](reference/gallery-windows-d3d11.png)
- [Green family with primary pressed on the software renderer](reference/gallery-windows-software.png)

Additional display scales, screen reader integration, macOS and Linux remain to be verified.

## Text field verification

On 7 December 2026 the separately configured host imported the staged
`UiTextField` on Windows 11 x64 with Qt 6.8.3 and MSVC 2022. Both CTest cases
passed at 1×. They cover typing, keyboard selection and replacement, Enter,
Tab and Shift+Tab navigation, and skipping a disabled field. They also
check the native Qt accessibility role, name, description and disabled
state. The rendered pixel checks cover the default fill and outline,
disabled colours, and the focus ring together with the error outline.

The Gallery reference shows the empty placeholder, focused search field,
invalid alias and disabled account ID. The Gallery probe verified that
the alias message clears when the value is corrected. Both captures are
900 × 610 at 1×. The updated package launched on both backends with the Qt kit removed from `PATH`.

- [Text field states on Direct3D 11](reference/text-field-windows-d3d11.png)
- [Text field states on the software renderer](reference/text-field-windows-software.png)

Screen readers, input methods, other display scales and other platforms
remain to be verified for the text field.

## Selection and switch verification

On 7 December 2026 both independent-host CTest runs passed on Windows 11
x64 at 1× with Qt 6.8.3 and MSVC 2022. They check opening, navigating,
accepting and cancelling the drop-down from the keyboard, pointer selection,
string and named-role models, live label changes and scrolling to a
selection in a 40-item model. The switch checks cover Space, clicking its
label, dragging its thumb, the mirrored thumb position and disabled input.
Both backends pass pixel checks for focus, the translucent tracks, the
enabled and disabled marks, and the mirrored bar. Qt accessibility checks
cover names, roles and switch state.

The Gallery probe selected a row with the pointer, toggled a switch and
scrolled after reducing the window height. These 900 × 760 captures show the
section at 1×. The updated package launched on both backends with the Qt kit removed from `PATH`.
Screen readers, additional display scales and other platforms remain to be
checked.

- [Selection and switches on Direct3D 11](reference/selection-windows-d3d11.png)
- [Open drop-down on the software renderer](reference/selection-popup-windows-software.png)

## Navigation verification

On 7 December 2026 both independent-host CTest runs passed on Windows 11
x64 at 1× with Qt 6.8.3 and MSVC 2022. They check a single Tab stop for
each group, both arrow-key axes, mirrored horizontal keys, Home and End,
pointer selection, disabled entries and focus with no selection. In a
constrained viewport the selected tab or sidebar entry scrolls into view.
Pixel checks cover the full selection outline in both orientations, the
thicker selection edge, translucent inactive fills, disabled fill and
the separate focus ring.
Qt accessibility checks cover the group and entry roles, names and
selection state.

The Gallery probe switched the content in both examples and checked that a
disabled destination kept the current page. The 900 × 880 references show
the default pages on Direct3D 11 and the changed pages on the software
renderer at 1×. The staged package launched on both backends with the Qt kit removed from `PATH`.
Screen readers, further display scales and other platforms remain to be
checked.

- [Navigation with the default pages on Direct3D 11](reference/navigation-windows-d3d11.png)
- [Navigation after switching pages on the software renderer](reference/navigation-windows-software.png)

## List verification

On 7 December 2026 both independent-host CTest runs passed on Windows 11
x64 at 1× with Qt 6.8.3 and MSVC 2022. They check pointer and keyboard
selection, activation on Enter and double click, scrolling to the last row
of a 60-item model, live role changes and removal, string and object arrays,
and skipping empty and disabled lists. The Qt accessibility checks cover
the list and row roles, names, detail and selected state. Pixel checks
cover the selected row, the focus ring and the disabled background.

The Gallery probe scrolled the event list and opened the last row on both
backends. The 900 × 880 references show the initial selection on Direct3D 11
and the focused list after scrolling on the software renderer. The staged package launched on both
backends with the Qt kit removed from `PATH`. Screen readers, further
display scales and other platforms remain to be checked.

- [Event list on Direct3D 11](reference/list-windows-d3d11.png)
- [Event list after scrolling on the software renderer](reference/list-windows-software.png)

## Component pages and wheel scrolling

The original continuous Gallery reproduced both scroll areas moving after
one wheel step over the event list. The component sidebar now selects a
page in a `StackLayout`, with scrolling contained in the event list.
[Qt Quick StackLayout documentation](https://doc.qt.io/qt-6.8/qml-qtquick-layouts-stacklayout.html)

On 7 December 2026 the Gallery regression tests passed on Windows 11 with
Qt 6.8.3, Direct3D 11 and software rendering at 1×. They cover all six pages
at the 840 × 560 minimum size, preservation of an edited field on return
to its page, and a shared colour-family change. Repeated wheel steps in
both directions move the event list while its viewport and the neighbouring
empty list stay in place. The staged app launched on both backends with the
Qt kit removed from `PATH`.

- [Button page at the 980 × 600 default size](reference/gallery-pages-button-windows-d3d11.png)
- [List page after scrolling at the 840 × 560 minimum size](reference/gallery-pages-list-windows-software.png)

The independent host also checks the Neutral family's component colours
and its inherited and locally overridden focus colours. The Gallery test
selects Neutral from the picker and verifies it on the text field and list
pages on both renderers at 1×. [Neutral on the Button page](reference/gallery-neutral-windows-d3d11.png)

## Panel

On 7 December 2026 both independent-host CTest runs passed on Windows 11
with Qt 6.8.3 and MSVC 2022 at 1×. The tests cover the optional header and
content sizing, accessibility metadata, keyboard navigation and activation
between header and body, and disabled children. The glyph test checks that
the symbol reserves space when present and releases it when removed.
Pixel samples verify the
chamfers, outline, corner accent and surface across all six families, plus
a live surface override and the disabled surface.

The Gallery tests passed on Direct3D 11 and the software renderer. They
check all seven pages at 840 × 560, the shared colour picker on the panel
page and the Reset action. Both 980 × 600 references were captured at
1× with Bahnschrift and Cascadia Mono. The compact heading and glyph were
also inspected at 1.5× on Direct3D 11. The staged app launched on both backends with the Qt kit removed from `PATH`, loading Qt Quick Shapes
from the install. Screen readers, further display scales and other
platforms remain to be checked.

- [Blue panel on Direct3D 11](reference/panel-windows-d3d11.png)
- [Neutral panel on the software renderer](reference/panel-windows-software.png)

## Page and section titles

The independent host checks that `UiTitle` sizes both variants, reserves
space for an optional symbol and exposes the accessible heading name and
description. The Gallery checks that each of its seven page selections
updates the accessible heading and subtitle at 840 × 560, and that the
component sidebar exposes its own subtitle. Both suites passed on
Windows 11 with Qt 6.8.3 on Direct3D 11 and the software renderer at 1×.
The panel references show the page and section variants together.
Both were also inspected at 1.5× on Direct3D 11.

## Modal dialog

On 7 December 2026 both independent-host CTest runs and the Gallery
suite passed on Windows 11 with Qt 6.8.3 and MSVC 2022 at 1×. The
independent host checks modal pointer blocking, Tab and Shift+Tab
wraparound, Escape rejection, acceptance, focus restoration, Qt
accessibility metadata for the title and subtitle, the rendered chamfers
and a surface colour after a theme change. The Gallery covers all eight
pages at 840 × 560 and opens the modal example from the Dialog page's
single button. It checks that cancellation and confirmation both close
the dialog and return focus to the button.

The references show the shared panel frame, subtitle and divider on the
open dialog with Cancel focused at 840 × 560.
The packaged Gallery loaded the packaged UI module and Qt Quick runtime on both backends
with the Qt kit removed from `PATH`. Screen readers, other display
scales and other platforms remain to be checked for the dialog.

- [Modal dialog on Direct3D 11](reference/dialog-windows-d3d11.png)
- [Modal dialog with the software renderer](reference/dialog-windows-software.png)

## Status indicators and key-value pairs

On 7 December 2026 both independent-host CTest runs and the Gallery
suite passed on Windows 11 with Qt 6.8.3 and MSVC 2022 at 1×. The
independent host checks status names and severity descriptions, the
information fallback for unknown status values, and the accessible
name of a key-value pair after its value changes and wraps.
Pixel checks verify that the four status symbols are centred in their
rings on Direct3D 11 and the software renderer.

The Gallery verifies that all ten pages fit at 840 × 560. The metric
demo updates FPS and frame time when simulated load changes and keeps
each label with its value when the row wraps. The software-rendered
reference shows simulated load and narrow layout enabled. Screen
readers, other display scales and other platforms remain to be checked
for these components.

- [Status indicators on Direct3D 11](reference/status-windows-d3d11.png)
- [Key-value pairs with a wrapped row on the software renderer](reference/key-value-windows-software.png)

## Slider and progress bar

On 7 December 2026 both independent-host CTest runs and the Gallery
suite passed on Windows 11 with Qt 6.8.3 and MSVC 2022 at 1×. The
independent host checks pointer clicks and drags, keyboard steps,
range limits, disabled input, vertical handle direction, right-to-left
layout and Qt accessibility roles and names. The progress tests check
the filled fraction, the indeterminate description, motion with
Reduced Motion enabled, pausing while hidden and continued motion
with a zero duration override.

The Gallery verifies all twelve pages at 840 × 560, including the
colour picker. The Slider page updates the stepped gain readout after
a keyboard step and a click. The continuous slider selects a fractional
value at the pointer position. The Progress page keeps the device
search segment moving with Reduced Motion enabled. Touch, window
minimization, screen readers, other display scales and other platforms
remain to be checked for these controls.

- [Stepped and continuous sliders on Direct3D 11](reference/slider-windows-d3d11.png)
- [Progress with Reduced Motion on the software renderer](reference/progress-windows-software.png)

## Shared effects and inline metrics

On 7 December 2026, the Gallery and the separately configured consumer
ran on Windows 11 x64 with Qt 6.8.3, MSVC 2022 and 1× scaling. The
consumer and Gallery suites passed with Direct3D 11 using the WARP
adapter and with the Qt Quick software backend. Earlier runs with the
default Direct3D adapter timed out during the full consumer suite.
The installed Gallery started on Direct3D 11 and Qt Quick software.

The consumer checks the shared profile, retained settings, live
uniform bindings, layer size and lifetime, Reduced Motion, release
while hidden and restoration. It samples rendered dialog pixels to
verify that Cinematic follows changes to the supplied backdrop and
that Effects Off and software rendering use the static fallback.
The Gallery tests drag the live glow control, commit the texture size
by pointer release and arrow key, and open and dismiss the preview.
They also operate all four effect switches by pointer and keyboard.
The consumer checks that switching off stops the rolling band or
releases the corresponding texture, and that switching on restores
the requested settings.
The inline readout checks cover wrapping a long label, changing units,
the shared right edge and the Qt accessibility name.

The 900 × 610 references show Cinematic with Reduced Motion on the
[Effects page](reference/effects-windows-d3d11.png) and the
[open dialog](reference/effects-dialog-windows-d3d11.png). Compare the
[software dialog](reference/effects-dialog-windows-software.png) and
the [narrow inline metrics](reference/key-value-inline-windows-software.png).
Minimization, effect costs on target hardware, composited contrast
measurements, screen readers and additional platforms remain open.

## Scene and panel grid

On 7 December 2026, the separately configured consumer and Gallery
suites passed on Windows 11 x64, Qt 6.8.3 and MSVC 2022 at 1× with
Direct3D 11 (WARP) and Qt Quick software rendering. The consumer sampled
rendered lines to check spacing, both opacities, the major interval,
the chamfer, all three alignments and movement of a parent item. It
also verified the Effects Off fallback, Reduced Motion and release
and restoration when the grid was hidden. The Gallery checked that
the controls fit at 840 × 560 and exercised mouse and keyboard
operation, preview offset and reset.

The 900 × 610 references show the anchored preview with GPU mode
requested. The software renderer displays the static fallback.
The installed Gallery started on both backends from the staged package. Both this
build and the preceding packaged build report startup binding-loop
warnings about the separate dialog sample's width. Grid minimization,
target hardware costs, composited contrast and other platforms
remain open.

- [Anchored grid on Direct3D 11](reference/grid-windows-d3d11.png)
- [Anchored grid with the software fallback](reference/grid-windows-software.png)

## Light and glass

On 7 December 2026, the separately configured consumer and Gallery
suites passed on Windows 11 x64, Qt 6.8.3 and MSVC 2022 at 1× with
Direct3D 11 (WARP) and Qt Quick software rendering. The consumer
sampled ambient light, halo pixels outside the emitter, blur,
dispersion and the translucent software tint. It checked the
bloom texture size, live radius, capture release, hidden views,
interference modes, scan sweep, stable noise and Reduced Motion.
In the Gallery at 840 × 560, the controls fit in the viewport,
the bloom size commits on pointer release, and the glass and
interference settings respond to keyboard and pointer input.

The 900 × 610 references use the Balanced profile with Reduced
Motion, ambient light, bloom, transparency and dispersion requested.
Window minimization, composited contrast, target-hardware cost and
other platforms remain part of the shared effects acceptance.

- [Ambient light and emission bloom on Direct3D 11](reference/light-windows-d3d11.png)
- [Glass blur and dispersion on Direct3D 11](reference/glass-windows-d3d11.png)
- [Translucent glass tint on the software renderer](reference/glass-windows-software.png)

## Effects navigation

The Gallery suite passed on Windows 11 x64 with Qt 6.8.3 at 1×
using Direct3D 11 (WARP) and Qt Quick software rendering. At
840 × 560 it checks pointer and keyboard navigation between the
Effects sections, retained selection after leaving and returning,
and shared effect profile and Reduced Motion settings. The existing
live sliders, committed resolution controls and modal preview are
also exercised through the new navigation.

- [Effects sections at the minimum window size](reference/effects-navigation-windows-d3d11.png)

## Emissive text and shared preview backdrop

The independent consumer and Gallery suites passed on Windows 11
x64 with Qt 6.8.3 at 1× using Direct3D 11 (WARP) and Qt Quick software
rendering. The consumer sampled pixels around headings and values,
checked that foreground glyph pixels stayed in place, and exercised
zero intensity, Effects Off, Reduced Motion and hiding a heading.
The Gallery switched from Light to Glass, Grid and Signal and checked
that bloom and the glass capture followed the selected settings.
Screen-reader behaviour, target-hardware effects cost and composited
contrast measurements remain part of the shared effects acceptance.

- [Key-value page with bloom enabled](reference/text-bloom-on-windows-d3d11.png)
- [Same page with bloom disabled](reference/text-bloom-off-windows-d3d11.png)

## Directional bloom

The independent consumer and Gallery suites passed on Windows 11 x64
with Qt 6.8.3 at 1× using Direct3D 11 (WARP) and Qt Quick software
rendering. The consumer compared the horizontal and vertical reach
of the readout halo and checked the foreground glyphs. The Gallery
test changed and restored the frequency using both buttons at the
minimum window size. The reference shows Cinematic with intensity
0.9, radius 8 and Reduced Motion enabled.

- [Directional bloom on the frequency readout](reference/directional-bloom-windows-d3d11.png)

## Additive bloom and streak

The independent consumer and Gallery suites passed on Windows 11 x64
with Qt 6.8.3 at 1× using Direct3D 11 (WARP) and Qt Quick software
rendering. The consumer sampled glyph cores and the additional
horizontal reach when Streak was enabled. It checked the capture size,
the independent switch, family selection, Reduced Motion and resource
release. The Gallery exercises both profile defaults, the Streak switch
and the adjustable frequency at the minimum window size.

The references hold the Cinematic bloom values constant while changing
the Streak switch with the Blue family selected.

- [Cinematic frequency readout with Streak](reference/frequency-bloom-streak-on-windows-d3d11.png)
- [Cinematic frequency readout with Streak switched off](reference/frequency-bloom-streak-off-windows-d3d11.png)

The violet variant was checked on the same Windows and Qt renderers.
The independent consumer sampled the extra horizontal light and checked
that the switch suppresses it. The violet snapshots use identical
Cinematic settings with Streak toggled. A repeat capture of the blue
reference agreed to within one 8-bit channel value per pixel.

- [Violet frequency readout with Streak](reference/violet-streak-on-windows-d3d11.png)
- [Violet frequency readout with Streak switched off](reference/violet-streak-off-windows-d3d11.png)

## Colour character

On 7 December 2026 the separately configured consumer and Gallery
suites passed on Windows 11 x64 with Qt 6.8.3 and MSVC 2022 at 1×
using Direct3D 11 (WARP) and Qt Quick software rendering. The
consumer checked family-scoped overrides, strength and profile
precedence, sampled edge refraction, depth and material pixels,
and checked motion and event state for the green, amber and red
effects. The Gallery checked the comparison and controls at
840 × 560 and exercised family changes, switching and keyboard
strength adjustment. Existing dialog sizing warnings can still
appear during the independent test startup.

- [Blue and Violet Streak comparison](reference/character-streak-windows-d3d11.png)
- [Amber measuring line and focus sweep](reference/character-measure-windows-d3d11.png)

The current Character page shows one preview above the selected
family's settings. The Gallery suite checked the readout position
for all six families at 840 × 560 on both renderers, including the
three families with a header action. It also checked the Violet
spacing slider and retention when changing families. The consumer
sampled the Violet depth grid before and after a spacing change.

- [Violet settings and fine depth grid](reference/character-violet-settings-windows-d3d11.png)
- [Amber settings and preview action](reference/character-amber-settings-windows-d3d11.png)

## Red signal distortion

On 8 December 2026 the separately configured consumer and Gallery
suites passed on Windows 11 x64 with Qt 6.8.3 at 1× using Direct3D 11
(WARP) and Qt Quick software rendering. The consumer sampled pixels
for flicker, idle displacement and the error burst. It checked the
stationary software path, Reduced Motion and layer release after the
burst or when hidden. The Gallery verified the red controls at
840 × 560 and checked that a button click records an error.

- [Red error burst at 6 px and 420 ms](reference/red-error-interference-windows-d3d11.png)

## CRT

On 8 December 2026 the separately configured consumer and Gallery
suites passed on Windows 11 x64 with Qt 6.8.3 at 1× using Direct3D 11
(WARP) and Qt Quick software rendering. The consumer sampled the
afterglow of a moved trace, the raster build, the stationary mask,
and the panel overlay. It checked the HSync event, Reduced Motion,
the software fallback and overlay release when hidden or switched off.
The overlay test sampled a header control with signal CRT disabled
and verified that its coordinates stayed fixed. The Gallery checked the
0–1.5 strength and 0–2 panel share ranges, the panel spacing, the 90 px
field, and the 6 px waveform inset at 840 × 560. The consumer also
measured the Amber scanline variation on the chart fill and exercised
the independent CRT switches with Signal and Character effects active.
The Gallery checked the Blue and Violet chart fills. The captures use
the GPU grid at its default 20 px pitch.

- [Amber scanlines across the chart with Panel CRT off](reference/crt-amber-windows-d3d11.png)
- [Violet shadow mask and colour fringing](reference/crt-violet-windows-d3d11.png)
- [Green phosphor afterglow after stepping the waveform](reference/crt-afterglow-windows-d3d11.png)

## Cinematic preset and Violet parallax

On 8 December 2026 the Gallery and separately configured consumer
passed on Windows 11 x64 with Qt 6.8.3 using Direct3D 11 (WARP) and
Qt Quick software rendering. At 840 × 560 the Gallery checked the
GPU grid selection on launch, separate Event and Continuous master
switches, all six switch and slider pairs and the Violet parallax
slider. The consumer checked simultaneous Event and Continuous
effects, animated Continuous noise, the stationary Reduced Motion
path and the Violet content offset against the fixed panel frame.

- [Independent Event and Continuous controls](reference/cinematic-continuous-windows-d3d11.png)
- [Violet depth and parallax strength](reference/cinematic-violet-parallax-windows-d3d11.png)

## Shared effects acceptance run

On 8 December 2026 the Release build and `all_qmllint` passed on Windows
11 x64 (build 26300) with Qt 6.8.3, MSVC 19.42.34436, CMake 3.29.5 and
Ninja. The independent consumer imported the freshly staged QML module.
The Gallery counted 20 passes per renderer. The consumer counted 107
passes with Direct3D 11 WARP and again with Qt Quick software rendering.
On Intel UHD Graphics (32.0.101.6129) and the GeForce RTX 4080 Laptop GPU
(610.88), the consumer reached the 30-second limit after reporting a
pass for `Crt::test_panel_coating_share_and_lifetime()`. The basic
render loop reproduced the limit on both GPUs. The Gallery also
reported startup binding loops for the Character panel's implicit width
and for the dialog's width and implicit width.

An instrumented Gallery at 1× played the Light and CRT scenes for three
seconds per setting after a 650 ms settling period. It measured intervals
between Qt frame swaps and GPU execution time from QRhi timestamps. DXGI
reported process-local segment usage at the end of each interval. Segment
usage on the integrated GPU refers to its local segment architecture.

| Adapter and Cinematic scene | Window | Swap interval p95 | GPU time p95 | Local segment usage |
|---|---:|---:|---:|---:|
| RTX 4080, Blue Light | 980 × 600 | 4.71 ms | 1.03 ms | 32.1 MiB |
| RTX 4080, Violet Light | 980 × 600 | 8.48 ms | 1.15 ms | 31.8 MiB |
| RTX 4080, Violet Light | 1440 × 900 | 8.32 ms | 1.61 ms | 46.8 MiB |
| RTX 4080, Blue CRT | 980 × 600 | 5.18 ms | 0.66 ms | 23.7 MiB |
| Intel UHD, Blue Light | 980 × 600 | 11.65 ms | 6.56 ms | 55.7 MiB |
| Intel UHD, Blue Light | 1440 × 900 | 12.21 ms | 7.31 ms | 73.9 MiB |
| Intel UHD, Blue CRT | 980 × 600 | 6.22 ms | 2.81 ms | 45.2 MiB |

Reduced Motion kept static passes and yielded two swaps over three
seconds in each sampled Light and CRT scene. Minimizing CRT dropped
both the optional shader items and swaps to zero on both GPUs.
Restoring and switching Cinematic back on recreated the shader items.
DXGI usage stayed approximately level on minimize, so these checks
establish shader item lifetime and rendering activity. Confirmation of
driver allocation reclamation needs a GPU resource trace. The short
runs supplied baseline timings and memory readings for the budget
follow-up below.

Rendered RTX captures were compared at 980 × 600 for Blue and Violet.
The comparison aligned glyph cores using Effects Off and sampled the
brightest nearby rendered background within five pixels, including the
bloom or CRT overlay. At the fifth percentile the Effects title gave
7.16:1 in Blue and 6.20:1 in Violet. In CRT, the panel title gave 4.29:1
and 4.86:1, and the Step signal label gave 6.83:1 and 8.23:1. The large
frequency readout dropped to 1.77:1 in Blue and 2.33:1 in Violet with
Cinematic. Reduced Motion still gave 1.77:1 and 2.43:1. Turning off
Streak with bloom still enabled raised the ratios to 2.38:1 and 3.53:1.
The ratios describe those rendered swatches. Focus contrast and other
families remain to be sampled.

The passing Gallery tests cover live and committed controls and the
renderer fallback across the four configurations.

### CRT and readout follow-up

The phosphor test reproduced a residual trace after the fade timer had
stopped. The effect now advances the feedback texture during the fade,
scales retention by elapsed frame time and clears the residual trace at
the end. CRT tests now sample asynchronous captures and compare scanline
rows from the same frame. All five CRT checks passed with vsync on both
physical adapters. The full consumer suite still ran into the time
limit in later effect tests. Disabling swap synchronization in the
Windows CTest graphics run allows the full set of image checks to
complete. On the same Windows and Qt configuration, the separate host
reported 107 passes each on RTX 4080, Intel UHD, Direct3D 11 WARP and the
Qt Quick software renderer. The Gallery suite reported 20 passes per
renderer with its regular swap settings.

Reducing emission on large readouts raised the frequency display's
fifth-percentile contrast at the Cinematic default to 6.22:1 in Blue
and 6.59:1 in Violet. With Reduced Motion the ratios were 6.51:1 and
7.18:1. The lowest sampled pairs in a stress setting with bloom
intensity and character strength at 1.5 and radius at 2 px were 3.57:1
and 3.18:1. Bloom and both family streaks remain active in these
captures. The consumer also checks adjacent-background contrast for the
large digits with full bloom intensity in both families.

### Rendered focus and control text

On 8 December 2026 a separate Qt Quick host rendered the staged module
on Windows 11 with Qt 6.8.3 at 1×. The scene put the controls on a
panel and in a modal dialog over a patterned backdrop. It exercised
all six default colour families on the RTX 4080 and Intel UHD with
Direct3D 11 and with the Qt Quick software renderer. Captures used
Effects Off and Cinematic with Reduced Motion. Additional cinematic
motion snapshots used the RTX 4080. The sample targets were 3:1 for
focus against its surroundings and 4.5:1 for ordinary enabled text.
[Non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)
and [text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)
explain these reference values.

The focus check applied the keyboard focus reason and measured the
bright stroke against the surrounding pixels within three pixels on
each side. Text samples used near-solid glyph pixels identified with
Effects Off and the underlying surface from matching label-free
captures. The panel and dialog applied the CRT and glass material
where the renderer supported them.

| Sample group | Lowest rendered ratio after the change |
|---|---:|
| Focus on buttons, fields, switch, tab, list, select, slider and dialog action | 4.33:1 |
| Active text, including button rest, hover and pressed states, selected tabs, list details, placeholders and dialog action | 4.91:1 |
| Disabled button, tab and input text | 5.04:1 |

The weakest sampled slider focus edge rose from 1.25:1 to 4.33:1
with the dark outline. The Blue primary hover label in Cinematic
rose from 3.97:1 to 4.91:1 after darkening the primary fills. The
selected row marker remains visible inside the list's focus frame.
The checks cover the default themes and the rendered states in the
scenes. Other display scales, custom themes and an exhaustive sweep
of animation phases remain outside this run.

### Windows render budget

The Windows 1× budget uses a 60 Hz frame period of 16.67 ms as a
planning target. Balanced reserves about half the period for work
outside the GPU pass. Cinematic reserves about a quarter. GPU time
comes from QRhi timestamps. Swap intervals measure Qt's submission
cadence on the test display. They provide a separate pacing check.

The instrumented Gallery used the Blue family and the staged QML
module. It started in Cinematic and used the
Gallery's profile switch, so Balanced retained individual options
enabled by Cinematic and applied its own bloom settings. On Windows 11
with Qt 6.8.3 and Direct3D 11, the probe sampled about eight seconds
per configuration after 650 ms of settling. Light and CRT ran at
980 × 600, and Light also ran at 1440 × 900. The largest p95 values
from those active phases were:

| Adapter | Balanced GPU p95 | Cinematic GPU p95 | Active swap interval p95 |
|---|---:|---:|---:|
| RTX 4080 Laptop GPU | 0.76 ms | 0.75 ms | 4.59 ms |
| Intel UHD Graphics | 6.71 ms | 6.72 ms | 8.77 ms |

Use the following initial acceptance limits for these Windows Direct3D
11 scenes at 1×, up to 1440 × 900 physical pixels. The memory limits are
allowances for the additional steady DXGI process usage, local plus
non-local, relative to Effects Off at the same size and on the same
adapter. The larger Cinematic allowance accommodates its larger bloom
capture and additional glass and lighting passes.

| Profile or state | GPU time p95 | Swap pacing | Additional DXGI usage |
|---|---:|---|---:|
| Off, idle | | At most one swap in 5 s after 3 s of settling | Reference |
| Balanced, animated | ≤ 8 ms | p95 ≤ 16.67 ms | ≤ 32 MiB |
| Cinematic, animated | ≤ 12 ms | p95 ≤ 16.67 ms | ≤ 64 MiB |
| Reduced Motion with static effects, or minimized | | At most one swap in 5 s after settling | |

Idle windows also use at most 2% of one logical CPU. Off and minimize
release optional shader items. Restore and profile reactivation bring
back the required rendering and animation. GPU timing applies to
active rendering.

In the 1440 × 900 follow-up, each adapter started with Off, then ran
Balanced for five seconds and Cinematic Light for thirty seconds after
three seconds of settling per phase. On Intel, Balanced read 1.75 MiB
below Off and Cinematic 10.68 MiB above it. The RTX readings were
3.26 MiB and 14.70 MiB above Off. The thirty-second Cinematic GPU p95
was 6.73 ms on Intel and 0.76 ms on the RTX. Swap p95 was 8.74 ms and
4.53 ms respectively.

At startup the first RTX Off sample recorded 17 swaps with zero
optional shader items after a 650 ms settling period. With three
seconds of settling, Off recorded zero swaps in five seconds at
1440 × 900 on either adapter, before and after the animated phases.
Idle CPU peaked at 0.31% of one logical CPU in those Off samples.
During the earlier eight-second samples, Reduced Motion and minimize
produced at most one swap on either adapter, with no measurable CPU
activity. Minimize released all optional shader items. Repeating the
profile switches and restoring the window brought the effects back.

The measured scenes meet the Windows budget at the tested sizes.
DXGI values are end-of-phase readings. The RTX still reported more
memory after returning to Off, so driver reclamation and peak memory
remain unverified. The thirty-second observation covers Cinematic
Light. Longer workloads, other families, other scales and platforms,
and transition latency remain outside this acceptance run.

## Measurement instruments

![Instruments page in the amber family](reference/instruments-amber-windows-d3d11.png)

Verified on Windows 11 x64 with Qt 6.8.3 and MSVC 2022 at 1×. The build and
`all_qmllint` complete, the separate host passes with Direct3D and the software
renderer (157 checks), and the Gallery page tests pass with both. Covered are
value clamping and the warning range, the needle and held peak with Reduced
Motion, heading normalisation, gaps in chart series, and the chart cursor by
keyboard and pointer. The page was looked at in the amber and blue Cinematic
profiles, with effects off and with the software renderer. The Gallery minimum
height grew to 720 pixels.

In the amber family the CRT scan lines reduce the legibility of the small axis
labels; contrast was not measured. The animated needle, frame time at high
update rates, screen readers, other scales, macOS and Linux were not checked.

## Symbols and touch sizes

![Navigation page with symbols and touch-sized controls in the Teal family](reference/symbols-touch-teal-windows-d3d11.png)

Verified on 24 December 2026 on Windows 11 x64 with Qt 6.8.3 and MSVC 2022 at
1×. The separate host passes with Direct3D and the software renderer (186
checks each). Covered are the compact and touch heights of eight controls, that
every symbol draws inside its bounds, symbol placement in left-to-right and
right-to-left buttons, chamfered corners and a bottom navigation that shares
the width. The samples were also looked at once in a Chromium browser with
Qt for WebAssembly.

The Gallery page test fails at the Instruments page, which is 7 pixels taller
than the minimum window. It fails the same way without this change. The other
20 Gallery checks pass. The height of menu entries and list rows, vertical
sliders, real touch devices, screen readers, other scales, macOS and Linux were
not checked.
