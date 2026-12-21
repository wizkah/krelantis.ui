# Measurement instruments

Display-only controls for measured values. All take a required `Theme` instance and follow its colour family. The host supplies the data, formats numbers and names the quantities; the controls do not sample or convert anything.

`UiVuMeter`, `UiCompass` and `UiChart` draw on a signal surface with corner brackets, so the host's CRT effects apply to the instrument face. Without effects, or with the software renderer, the face is static geometry with the same information.

## UiSegmentMeter

A row of slanted segments.

| Property | Meaning |
|---|---|
| `value` | 0..1; other values are clamped, non-finite values show as 0 |
| `warnAt` | Start of the warning range, 0..1; 1 (default) has none |
| `segments` | Number of segments, default 20 |

The warning range is outlined before it is reached and drawn brighter with an outline when lit. `warning` is true while a segment in that range is lit.

## UiReadout

A labelled value with an optional unit, level and detail line. `size` is `UiReadout.Compact` (label and value in one row) or `UiReadout.Large` (large digits with glow below the label).

| Property | Meaning |
|---|---|
| `label`, `value` | Required; `value` is a formatted string |
| `unit`, `detail` | Optional text |
| `level`, `warnAt` | Position in the range, 0..1, shown as a segment meter. `NaN` (default) hides it |

Above the warning level a triangle appears beside the value. The accessible name is label, value and unit.

## UiVuMeter

A needle over a segmented arc with a peak marker.

| Property | Meaning |
|---|---|
| `label`, `valueText` | Name and formatted reading |
| `level` | 0..1 |
| `warnAt` | Start of the warning range, default 0.8 |
| `scaleLabels` | Strings spread evenly along the scale |
| `peakHold` | Shows the highest recent position, default true |

The needle takes about 300 ms and overshoots slightly. The peak is held for 1.2 s and then falls. With `reducedMotion` (default from the theme's effect settings) the needle follows immediately and the peak drops without an animation.

## UiCompass

A heading-up compass: the ring turns under a fixed index and the middle shows the heading and wind direction.

| Property | Meaning |
|---|---|
| `heading` | Degrees, 0 north and 90 east; any finite value is normalised |
| `bearing` | Optional target direction in degrees, shown as a hollow diamond on the ring. `NaN` (default) hides it |
| `windNames` | Eight names clockwise from north, used on the ring and in the middle; English by default |

North is a filled triangle. The ring turns the short way round, or immediately with `reducedMotion`.

## UiChart

Lines for up to three series over `capacity` samples, newest at the right. Further series are ignored.

| Property | Meaning |
|---|---|
| `series` | `[{ name, values }]`; values are aligned at their newest end and a non-finite value leaves a gap |
| `minimum`, `maximum` | Value range |
| `capacity` | Number of sample slots, default 120 |
| `sampleInterval` | Seconds between samples; 0 (default) hides the time labels |
| `unit`, `decimals` | Formatting of the legend and value axis |
| `title` | Accessible name |
| `compact` | Trace only, without axes, legend, focus or cursor |

Assign a new `series` array to update the chart; changing an array in place is not observed.

With `sampleInterval` set, each new array counts as one new sample and the traces glide to their new position over that interval. The cursor and reduced motion hold them still. `persistenceScale` (default 0.3) sets the chart's share of the phosphor afterglow.

Series are told apart by dash pattern and lightness. Hovering shows a cursor whose values replace the current ones in the legend. With keyboard focus, Left and Right move the cursor and Escape removes it. The accessible description lists the values under the cursor, or the newest ones.

## Limits

Each update rebuilds the affected geometry. Frame time at high sample rates or large capacities has not been measured. Screen readers have not been tested.
