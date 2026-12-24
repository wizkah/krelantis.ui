# Starting token catalogue

The executable catalogue defines provisional sRGB colours, including translucent switch, tab and list fills. Each colour has type `color`. Sizes use logical pixels and durations use milliseconds. [Tokens.js](../../qml/Tokens.js)

| Role | Default | Purpose |
|---|---|---|
| background | #071014 | Application background |
| surface | #133238 | Raised control surface |
| fieldSurface | #0C2126 | Enabled input fill |
| fieldBorder | #5E8186 | Input outline at rest |
| switchUncheckedFill | #E60E1E21 | Unchecked track fill at 90% opacity |
| switchUncheckedBorder | #3A6A70 | Unchecked track outline |
| switchUncheckedThumb | #7EA6A8 | Unchecked thumb and zero mark |
| switchCheckedFill | #E6375AB5 | Blue-family checked track fill at 90% opacity |
| switchCheckedThumb | #DCEBFF | Blue-family checked thumb |
| switchCheckedMark | #BFD3FF | Blue-family checked bar |
| tabFill | #CC0D172C | Blue-family unselected tab fill at 80% opacity |
| tabHover | #E6172746 | Blue-family unselected hover fill at 90% opacity |
| tabHoverText | #BFD3FF | Blue-family unselected hover label |
| tabSelectedFill | #263D78 | Blue-family selected fill and unselected outline |
| tabSelectedText | #DCEBFF | Blue-family selected label |
| listDivider | #66263D78 | Blue-family row divider at 40% opacity |
| listSelectedFill | #E6172746 | Blue-family selected row fill at 90% opacity |
| panelSurface | #101F2D | Blue-family panel surface |
| signalBackground | #0D172C | Blue-family chart background |
| signalBorder | #263D78 | Blue-family chart outline and instrument grid |
| signalBars | #4B7BFF | Blue-family waveform amplitude bars |
| panelBorder | #375AB5 | Blue-family panel outline |
| disabledBorder | #3A6A70 | Disabled control border |
| text | #D8F1ED | Primary text |
| textSecondary | #A1B8BB | Secondary text |
| readoutText | #DCEBFF | High-luminance text for blue instrument readouts |
| disabledText | #7EA6A8 | Disabled label |
| disabledSurface | #0E1E21 | Disabled control surface |
| accent | #7FA9FF | Blue-family control border and accent |
| focus | #BFD3FF | Blue-family keyboard focus indicator |
| success | #86F0A8 | Success status |
| warning | #F0C56F | Warning status |
| error | #F08A95 | Error status |
| info | #7FA9FF | Information status |
| fontFamily | Segoe UI | UI font family, string |
| displayFontFamily | First installed display family | Display headings, string |
| monoFontFamily | First installed monospace family | Secondary headings and technical labels, string |
| fontSize | 12 | Initial control text, real, px |
| spacing | 8 | Control spacing, real, px |
| radius | 2 | Control corner radius, real, px |
| minimumTargetSize | 0 | Smallest height of interactive controls, real, px. Zero keeps the compact sizes. |
| motionDuration | 100 | Short transition, integer, ms |
| progressSweepDuration | 1400 | Indeterminate progress sweep, positive integer, ms. Nonpositive overrides use the default. |

The display font order is Rajdhani, Eurostile Extended, Bahnschrift and
Segoe UI. The monospace order is JetBrains Mono, Cascadia Mono, Consolas
and Courier New. Each role defaults to the first installed family in its
list, or the last entry for platform font substitution. Applications can
override either role with a font family name.

The module ships no font files. A host that bundles its own fonts loads them
with `QFontDatabase` or `FontLoader` and sets the roles in `application`. In a
browser no system fonts are available, so a host built for WebAssembly has to
do this to avoid Qt's fallback font. The defaults only consider families that
are registered before the module is first loaded.

Family | accent | focus
---|---|---
blue | #7FA9FF | #BFD3FF
green | #86F0A8 | #C8FFD6
amber | #F0C56F | #FFE2A8
red | #F08A95 | #FFD1D6
violet | #A998FF | #DDD6FF
teal | #7FD7CC | #BFF0E8
neutral | #A1B8BB | #C5D5D8

Button roles use the same family's shades. `buttonText` uses shade
200, `buttonPrimaryText` 100, `buttonFill` 900, `buttonHover` 700,
`buttonPressed` 800 and `buttonBorder` 600. The opaque primary resting and
hover fills use the colours recorded under `buttonPrimary` and
`buttonPrimaryHover` in the executable catalogue. The button
uses a 30 px height, minimum width of 64 px, 14 px horizontal
padding, semibold uppercase text and 1.2 px letter spacing. Its optional
primary variant uses the family's filled treatment. Animation and the press
impulse are not yet implemented.

The Neutral family uses the utility shades for the same component roles.
Its primary hover fill is `#465F65`, yielding 5.66:1 with the default
primary label.

The Teal family has no effect character of its own. It uses the neutral bloom
and adds no family-specific CRT or character effects.

## Selection

The neutral colours, family shades, status-to-family mappings, 8 px spacing and 100 ms hover duration come from the project's initial design study. Surface uses its `panel` shade; disabled surface uses `raised`, and disabled text uses `textMuted`. These disabled mappings are provisional. The 12 px control text and 2 px control radius follow the same study. Segoe UI is a single installed-family fallback choice instead of an ordered font list: font availability and a cross-platform fallback policy remain open. The study's broader spacing scale, motion durations, full palettes, opacity and effect values are not yet semantic roles. The focus choice and all status and disabled combinations require visual and accessibility review.

`Theme` resolves each role from local overrides, application overrides, family, then shared defaults. Unknown families fall back to blue. Omitted or null overrides inherit; zero is a value. Replace an override object when changing it so QML observes the change. The caller supplies application values to each scope; there is no implicit scope inheritance yet. Override types and contrast are the caller's responsibility. The preview and API are provisional until checked with Qt.

## Numerical contrast check

On 6 December 2026, opaque sRGB relative-luminance calculations gave primary text 11.50:1 on surface and 16.21:1 on background, secondary text 6.55:1 on surface, and disabled text 6.45:1 on disabled surface. Focus against surface is blue 9.07:1, green 12.15:1, amber 10.83:1, red 9.96:1 and violet 9.82:1; the preview's local amber focus against background is 15.27:1. These calculations cover the listed solid colours only, not antialiasing, compositing, user overrides, indicator geometry or visual accessibility. The disabled values are reported for information. Visual inspection is still required.

The opaque button fills give these minimum label-to-fill ratios across
all six default colour families.

| Variant | Rest | Hover | Pressed |
|---|---:|---:|---:|
| Secondary | 11.16:1 | 6.02:1 | 8.60:1 |
| Primary | 5.82:1 | 5.66:1 | 10.82:1 |

The primary rest and hover values reflect the palette adjusted after the
8 December 2026 rendered contrast review. The keyboard focus stroke uses
the family focus colour with a dark outline from the theme's `background`
role. See the [rendered control samples](../testing/Gallery.md#rendered-focus-and-control-text).

For the text field, default input and placeholder text give 14.05:1 and
8.00:1 against `fieldSurface`. Its default border gives 3.93:1 against the
fill and 3.22:1 against `surface`. The error colour gives 6.96:1 against
the field fill. The disabled text and fill reuse the shared pair above.
Neutral focus against `surface` is 9.01:1.

The highlighted selection text uses `background` against the family
`accent`, with a minimum ratio of 7.89:1. The checked switch uses family
shades 600 for the fill, 100 for the thumb and 200 for the bar. After
compositing the fills over `background` and `surface`, the minimum ratios
against the fill are 3.94:1 for the checked thumb, 3.72:1 for the bar and
6.33:1 for the unchecked thumb and zero.

The tab fills use family shades 900, 800 and 700 for rest, hover and
selection. The hover and selected labels use shades 200 and 100. After
compositing over `background` and `surface`, the minimum label-to-fill
ratios across the default families are 7.61:1 at rest, 8.62:1 on hover and
6.66:1 when selected. The selection outline and thicker edge use `accent`,
with a minimum 4.04:1 ratio against the selected fill.

List dividers and selected fills use family shades 700 and 800
respectively. With the selected fill composited over `background`, the
minimum ratios across the six families are 10.78:1 for `text`, 6.14:1 for
`textSecondary` and 6.10:1 for the `accent` selection outline.

The panel surface uses an opaque tint for each family. Across the first six
surfaces, heading text has a minimum 13.11:1 contrast ratio and secondary
heading text has a minimum 7.46:1 ratio.

Calculated on 24 December 2026 for the Teal family: focus against `surface`
is 10.93:1. Button labels reach at least 6.16:1 on secondary and 5.97:1 on
primary fills. Composited over `background` and `surface`, tab labels reach at
least 7.26:1, row text 6.01:1 and the checked switch thumb 4.27:1 and bar
3.62:1. Panel text reaches 12.74:1 and secondary panel text 7.25:1.
