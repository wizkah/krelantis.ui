# Effect settings and materials

Set `Theme.effects` to an `EffectSettings` instance. Share that instance
among the themes in a window or application for a common effect profile and
motion preference. A theme without settings uses the static appearance.
The settings belong to the host, which may store its own preferences.

| Property | Default | Supported values and timing |
|---|---:|---|
| `profile: int` | `EffectSettings.Off` | `Off`, `Balanced` or `Cinematic`, effective at runtime. Unknown values use the static appearance. |
| `reducedMotion: bool` | `false` | Applies immediately across all linked themes. Static effects may remain. Indeterminate progress runs at half speed by default and allows a component-level override. |
| `scanlinesEnabled: bool`, `rollingBandEnabled: bool` | `true` | Toggle each signal effect immediately in Balanced or Cinematic. Reduced Motion also suppresses the rolling band. |
| `glowEnabled: bool`, `refractionEnabled: bool` | `true` | Toggle each Cinematic effect immediately and release its optional texture when switched off. |
| `scanlineStrength: real` | 0.35 | 0–1. Takes effect on the next rendered frame. |
| `scanlineSpacing: real` | 4 | 3–12 logical pixels. Takes effect on the next rendered frame. |
| `bandSpeed: real` | 0.25 | 0–2 cycles per second. Takes effect on the next rendered frame. Zero stops the band. |
| `glowIntensity: real` | 0.55 | 0–1. Takes effect on the next rendered frame while glow is active. Zero releases the glow layer. |
| `glowResolution: int` | 128 | 64–512 pixels per side. Assign the committed value when editing finishes. The Gallery uses a slider whose value updates on release. |
| `refractionStrength: real` | 0.45 | 0–1. Takes effect on the next rendered frame while refraction is active. Zero releases the capture. |

The renderer clamps finite numeric values to the supported ranges. A
non-finite real uses the default spacing or disables the corresponding
effect strength or speed. The requested settings remain available when a
profile, individual switch, renderer or motion preference suppresses
their effects.

`Balanced` enables scanlines and a subtle rolling band on the shared
panel and dialog frame. `Cinematic` adds a static accent glow and
strengthens the rolling band. With an explicit scene source, it also
refracts the scene inside a dialog. Refraction continues to reflect host
content changes under Reduced Motion. All effects are composed behind
control content. The Qt Quick software backend and `Off` use the static
frame and overlay. Hiding or minimizing the relevant view releases the
optional resources and stops its decorative animation.

```qml
import QtQuick
import krelantis.ui 1.0 as Ui

Window {
    Ui.EffectSettings { id: preferences; profile: Ui.EffectSettings.Cinematic }
    Ui.Theme { id: theme; effects: preferences }

    Item {
        id: scene
        anchors.fill: parent

        Ui.UiButton {
            theme: theme
            text: qsTr("Open preview")
            onClicked: preview.open()
        }
    }

    Ui.UiDialog {
        id: preview
        theme: theme
        title: qsTr("Preview")
        backdropSource: scene
    }
}
```

Give `UiDialog.backdropSource` a separate, untransformed item in the
same window, positioned in the overlay's coordinate space. A direct
visual child of the window works. The item must exclude the dialog and
its overlay. The dialog samples its own footprint in the scene. The
static material works without a source.

## Grid

Place a `UiGrid` behind the window content and assign its required
`theme: Theme`. Panels and dialogs draw the matching grid on their
frames whenever their theme shares the grid preferences. The scene
grid stays aligned to the window. Place it in the same window and use
translation-only positioning for scene-aligned grid surfaces.

| Property | Default | Supported values and timing |
|---|---:|---|
| `gridMode: int` | `EffectSettings.GridOff` | `GridOff` releases the grid. `GridStatic` draws a shader-free grid. `GridGpu` uses a shader in Balanced and Cinematic on RHI, with a static fallback on other renderers and in Effects Off. Unknown values turn the grid off. |
| `gridAlignment: int` | `EffectSettings.GridGlobal` | `GridGlobal` continues the background grid across panel and dialog frames. `GridLocal` uses an accent tint with the same window coordinates. `GridAnchored` uses the accent tint with each frame's own origin. Unknown values use global alignment. |
| `gridSpacing: real` | 20 | 6–48 logical pixels. |
| `gridMinorOpacity: real` | 0.16 | 0–0.5. |
| `gridMajorOpacity: real` | 0.22 | 0–0.6. |
| `gridMajorEvery: int` | 4 | 0–8. Zero disables major lines and leaves the minor grid. |

Grid properties apply live. The grid clamps the numeric controls and
uses the default spacing or zero opacity for non-finite values.
`resetGrid()` restores the alignment and numeric settings while
retaining the selected grid mode and effect profile. Reduced Motion
leaves the stationary grid visible. Hiding or minimizing a view
releases its grid renderer. The Gallery's Effects page exposes the
settings and a panel that can be moved to compare the alignments.

## Scene lighting, glass and signal effects

Place `UiSceneEffects` under the controls, with its required
`theme: Theme`. For bloom, assign `emissionSource: Item` to a separate
visible item of the same size, aligned to the effect in the same window.
Its transparent areas emit no light. Draw only the scene's emitters into
that item and exclude the effect itself. The component adds one blurred
composite for the scene. The emitters can remain visible above it.

Visible headings and readout values emit light in Balanced and
Cinematic when bloom is enabled. They share the intensity and radius
of scene bloom. A separable Gaussian spreads the glow farther
horizontally than vertically. The original glyphs render directly.
A separate emission mask and blurred texture use the committed
bloom resolution. Their light is added to the rendered surface.
Blue and violet headings and large readouts can also emit a horizontal
streak. Blue uses a highlight-weighted 90 px streak. Violet uses a
shorter 38 px Gaussian falloff with vertical softening.
Reduced Motion keeps the stationary light around the glyphs. Effects
Off and the Qt Quick software backend render the original text directly.

Both `UiPanel` and `UiDialog` accept `backdropSource: Item`. Supply a
translation-only item in the same window, behind the surface and
excluding the surface and its overlay. Dialog backdrops use the window
overlay's coordinate space. The surface without a capture uses a tint.

| Property | Default | Supported values and timing |
|---|---:|---|
| `ambientEnabled: bool`, `ambientDynamic: bool` | `false` | Enable the light and its drift independently. Reduced Motion keeps the light stationary. |
| `ambientIntensity: real` | 0.2 | 0–0.6. Zero releases the light layer. |
| `bloomEnabled: bool` | `false` | Enable text bloom and scene bloom where an emission source is available. Turning it off releases the capture and blur buffers. |
| `bloomStreakEnabled: bool` | `true` | Enable the separate horizontal streak for blue and violet headings and large readouts when bloom is active. Both variants reuse a bloom texture. |
| `bloomIntensity: real` | 0.55 | 0–1.5. Zero releases the bloom layers. |
| `bloomRadius: real` | 8 | 2–24 logical pixels. The colour family shapes the radius and brightness of local text bloom. |
| `bloomResolution: real` | 0.25 | 0.125–1 of the capture dimensions. Commit the selected value when editing finishes. |
| `transparencyEnabled: bool` | `false` | Enable the translucent panel and dialog material. Without scene capture it uses a translucent tint, including on the software renderer. |
| `glassBlur: real` | 6 | 0–12 logical pixels when transparency and capture are available. |
| `dispersionEnabled: bool`, `dispersionAmount: real` | `false`, 1 | Enable tint separation up to 3 logical pixels in the glass capture. |
| `parallaxEnabled: bool`, `parallaxStrength: real` | `false`, 4 | Enable up to 12 logical pixels of offset on the ambient and glass layers. Reduced Motion suppresses the offset. |
| `violetParallaxStrength: real` | 3 | Up to 12 logical pixels of input offset for Violet depth. Its far grid, middle plate and panel content move at different rates. |
| `parallaxInput: point` | `(0, 0)` | Host-supplied normalized horizontal and vertical input in −1–1. The host can set it to the centre when input leaves the view. |
| `interferenceMode: int` | `EffectSettings.InterferenceOff` | Select `InterferenceIndependent` to use the Event and Continuous master switches. Existing consumers can also select `InterferenceOff`, `InterferenceEvent` or `InterferenceContinuous`. |
| `eventEffectsEnabled: bool`, `continuousEffectsEnabled: bool` | `false`, `false` | Independently enable each group in `InterferenceIndependent`. Both groups can run together. |
| `interferenceEnabled: bool`, `interferenceAmount: real` | `true`, 0.6 | Enable Event interference and set its strength from 0 to 1. |
| `continuousInterferenceEnabled: bool`, `continuousInterferenceAmount: real` | Follow the Event settings | Override the Continuous switch and strength independently. |
| `scanSweepEnabled: bool`, `scanSweepIntensity: real` | `false`, 0.55 | Enable the event sweep and set its intensity from 0 to 1. Reduced Motion suppresses it. |
| `noiseEnabled: bool`, `noiseAmount: real` | `false`, 0.05 | Enable Event noise with a strength of 0–0.2. The existing Off and Event modes continue to use these settings for stationary surface noise. |
| `continuousNoiseEnabled: bool`, `continuousNoiseAmount: real` | Follow the Event noise settings | Override the Continuous noise switch and strength. With motion enabled the noise varies at 24 Hz. |
| `continuousScanSweepEnabled: bool`, `continuousScanSweepIntensity: real` | `false`, 0.55 | Enable the repeating Continuous sweep and set its intensity from 0 to 1. Reduced Motion keeps Continuous noise stationary and suppresses both sweeps and event bursts. |

These settings are live except for the committed bloom resolution.
Finite numbers clamp to their supported ranges. Non-finite strength,
offset and glass values resolve to zero. A non-finite bloom radius
or resolution uses its default. Balanced and Cinematic allow the
new effects. The shader-free path keeps controls operational with
the selected static tint in either profile. Effects Off releases
captures and decorative clocks and restores the ordinary frame.
Visibility and window minimization also release the optional passes.

The Gallery starts in Cinematic with the GPU grid selected and loads
presets when switching profiles in Effects. Balanced
uses bloom intensity 0.55, radius 8 and resolution 0.25. Cinematic uses
0.9, 14 and 0.5, selects the GPU grid and enables the other effects
supported by the active family and renderer. Cinematic enables both
groups. Event starts with interference at 0.8 and the event sweep.
Continuous starts with noise at 0.035. Each group exposes its own
Interference, Noise and Scan sweep switches and strengths. Disabling a
group retains its settings.

Call `triggerSignalEffect()` on a visible panel or open dialog to
start the requested Event effects. Host feedback
that carries information should also be communicated through the
control's text, state or accessible description.

## Colour character

Use `characterStrength: real` to scale the family effects from 0 to 1.5.
The default follows the profile at 0.8 in Balanced and 1 in Cinematic.
Zero suppresses the family effects and restores the common bloom
shape. Effects Off preserves the settings.

Call `setCharacterEffectEnabled(family, effect, enabled)` for a
supported pair. `supportsCharacterEffect(family, effect)` reports
availability. `characterEffectEnabled(family, effect)` gives the
requested state. Hosts can persist `characterOverrides`, a map
from family names to maps of effect names and Boolean values.
Replace the map when loading stored settings to notify bindings.
Unsupported pairs are ignored. Streak and the three red signal
effects are on by default for their supported families. The other
character effects are opt-in.

Use `characterParameterRange(family, key)` to check availability
and obtain the minimum, maximum and UI step. Read the effective
numeric value with `characterParameter(family, key)` and change it
with `setCharacterParameter(family, key, value)`. Finite values
clamp to the available range. The saved `characterParameters` map
uses the same family keys as `characterOverrides`, mapped to numeric
settings. Numeric settings apply live. Duration changes apply to the
next event.

| Family | Effect keys |
|---|---|
| Blue | `streak` and `edgeRefraction` |
| Green | `pulse` and `lock` |
| Amber | `grain`, `measure` and `focusSweep` |
| Red | `contrastPulse`, `flicker`, `idleInterference` and `alertInterference` |
| Violet | `streak`, `depth` and `material` |

| Family | Available parameter ranges |
|---|---|
| Blue | `streak` 0–1, `streakLength` 6–90 px, `edgeRefraction` 0–3 px |
| Green | `pulse` and `lock` 0–1, `pulseRate` 0.1–1 Hz, `lockDuration` 200–1600 ms |
| Amber | `grain` 0–0.2, `grainSize` 1–4 px, `measure` and `focusSweep` 0–1, `measureDuration` 200–1600 ms |
| Red | `contrastPulse` 0–1, `contrastDuration` 200–1600 ms, `flicker` 0–0.12, `idleInterference` 0–2 px, `alertInterference` 0–8 px, `alertDuration` 100–1200 ms |
| Violet | `streak`, `depth` and `material` 0–1, `streakLength` 6–48 px, `streakSoftness` 1–8 px, `depthSpacing` 4–20 px |

Streak uses the emitting text and obeys the global bloom and Streak
switches. Blue edge refraction distorts the scene near the frame.
Violet depth draws a second grid at 8 px spacing by default with a vertical
fade and a translucent plate. The panel body, plate and grid move at
different rates when parallax is active. The panel frame and title stay
fixed. The Character page exposes the Violet parallax distance as
**Parallax strength**. Material adds a tinted rim. Edge refraction and Material require an
explicit backdrop. Amber grain remains stationary. Call
`triggerSignalEffect()` to acquire a green signal, run the amber
measuring line and focus sweep, or mark a red event. Reduced Motion
suppresses the continuous green pulse and the moving Amber and Red
effects. The green lock can still acknowledge the event with a
stationary opacity fade. The Qt Quick software renderer uses the
underlying frame and controls.

### Red signal surface

Place instrument content inside `UiSignalSurface` and assign its
required `theme: Theme`. In Balanced or Cinematic, the red family
can apply mild brightness flicker and continuous horizontal row
displacement to that content. Their defaults are 0.06 and 0.9 px.
`triggerAlert()` starts a more pronounced row and block displacement
and temporarily strengthens enabled flicker. The default burst
uses a base displacement of 3 px and lasts 220 ms. The host should
also expose an error through its status or text. The Gallery's
**Raise error** demonstrates the burst with a counted status.

The contrast pulse remains a frame effect. Hosts can use the
signal surface for readable instrument content and keep the preview
controls outside the affected area. Effects Off, Reduced Motion and
Qt Quick software rendering show the ordinary content.

## CRT

Set `crtEnabled: bool` for chart and signal surfaces and
`panelCrtEnabled: bool` for the whole-panel overlay. Each switch is
independently available in Balanced and Cinematic and defaults to off.
`crtStrength: real` ranges from 0 to 1.5 and defaults to 0.8 in Balanced
and 1 in Cinematic. It scales both CRT passes. The Signal and Character
settings retain their own switches and strength.

Each CRT switch defaults to `true`. `supportsCrtEffect(family, key)`
reports the effect available for a family.

| Key | Switch | Family and behaviour |
|---|---|---|
| `scan` | `crtScanlinesEnabled` | Blue, Green, Amber and Red use pitches of 3, 2, 4 and 2 logical pixels respectively. |
| `roll` | `crtRollingBandEnabled` | Blue rolls a band through the window. |
| `idle` | `crtIdleInterferenceEnabled` | Red adds slight row displacement on the signal and faint lines on the panel. |
| `flicker` | `crtFlickerEnabled` | Red varies the brightness. |
| `hsync` | `hsyncEnabled` | Blue and Red occasionally shift a narrow row band. The host can call `UiSignalSurface.triggerSyncLoss()` to demonstrate the transient shift. |
| `persistence` | `persistenceEnabled` | Green retains the previous trace briefly. Assign the trace item to `persistenceSource` and change `persistenceKey: var` when the trace changes. The source defaults to the full signal content. `persistenceStrength` (0 to 1.5, default 1) scales how long and how brightly the trace remains; 0 removes it. `UiSignalSurface.persistenceScale` adjusts it for one surface; the product of both is limited to 6 for long trails. `UiVuMeter`, `UiWaveform` and `UiSpectrum` expose the same `persistenceScale`. `UiChart.persistenceScale` defaults to 0.3, because a scrolling trace looks doubled and jerky at full strength. |
| `raster` | `rasterBuildEnabled` | Amber builds the signal from top to bottom after `UiSignalSurface.triggerRasterBuild()`. |
| `beam` | `scanBeamEnabled` | Amber runs a narrow scan beam across the signal. |
| `mask` | `shadowMaskEnabled` | Violet applies a stationary RGB grille. |
| `fringing` | `colourFringingEnabled` | Violet offsets the red and blue channels around the signal. |

Wrap a chart or signal display in `UiSignalSurface`. Its `crtSignalEnabled`
property controls signal-specific CRT and defaults to true. Its
`backgroundColor` defaults to transparent. Set it to the chart fill
to make scanlines and other CRT shading cover the full signal field.
Use `redCharacterEnabled: false` on a dedicated CRT preview to isolate
the CRT flicker and idle interference. Character's error interference
remains event-driven.

Panel CRT adds a coating over the whole panel, including headings,
labels and controls. `panelCrtShare: real` ranges from 0 to 2
and defaults to 1, which applies half the family effect strength.
The coating uses the signal's window position and animation phase
for scanlines, the rolling band, tear highlights and the scan beam.
Panels and dialogs use the same overlay. Signal displacements and
phosphor feedback stay within the signal display.

Reduced Motion keeps the stationary mask, colour fringing and
scanlines, along with the trace decay after a data change. Effects Off,
hiding or minimizing a view and
the Qt Quick software renderer release optional CRT resources.
The Gallery's **CRT** section previews the active family and
lets the host step the waveform or trigger a sync loss.
