# Slider and progress bar

## Slider

`UiSlider` uses Qt Quick's Slider for pointer, touch and keyboard input.
Supply a `theme`, an `Accessible.name` and the range (`from`, `to`).
Use `value` to read or set the current value and `moved` to handle user
changes. A positive `stepSize` applies to arrow keys and snaps pointer
input by default. Use `stepSize: 0` for continuous pointer input. Choose
`snapMode` and `live` for changes that should
wait until release. Use `orientation` for horizontal or vertical layout.
[Qt Quick Slider API](https://doc.qt.io/qt-6.8/qml-qtquick-controls-slider.html)

Tab moves focus to an enabled slider. Arrow keys move the handle along
the track, respecting the horizontal reading direction. The focus ring
uses `focus`. The track uses `fieldSurface` and `fieldBorder`, and the
filled section uses `accent`. Pressing or hovering colours the handle
with `accent`. Disabled sliders use the shared disabled roles.

## Progress bar

`UiProgressBar` uses Qt Quick's ProgressBar. Supply a `theme` and an
`Accessible.name`, then bind `value` to progress between `from` and
`to`. Set `indeterminate` for operations with unknown completion. The
bar exposes a progress role and an accessible description of the
indeterminate state. It stays out of tab navigation.
[Qt Quick ProgressBar API](https://doc.qt.io/qt-6.8/qml-qtquick-controls-progressbar.html)

The indeterminate sweep runs at half speed with Reduced Motion. The
control reads `Theme.effects.reducedMotion` by default. Set
`reducedMotion` on the control to override that preference. The moving
segment stops while hidden, minimized
or disabled. The track uses
`fieldSurface` and `fieldBorder`. The fill uses `accent`, or
`disabledText` when disabled. The `progressSweepDuration` token controls
the regular duration of an indeterminate sweep. Nonpositive overrides
use the default duration. Both controls use Qt Quick geometry and support
the Qt Quick software renderer.

```qml
import QtQuick
import krelantis.ui 1.0 as Ui

Column {
    spacing: theme.spacing
    Ui.Theme { id: theme }

    Ui.UiSlider {
        theme: theme
        Accessible.name: qsTr("Gain")
        from: -60
        to: 0
        value: -30
        stepSize: 5
    }

    Ui.UiProgressBar {
        theme: theme
        Accessible.name: qsTr("Download")
        value: 0.6
    }
}
```
