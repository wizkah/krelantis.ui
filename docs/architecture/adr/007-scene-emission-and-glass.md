# ADR 007 · Scene emission and glass

**Status:** Accepted

## Context

The host can light a scene and give windows and panels translucent
materials. Bloom must follow sources intended to emit light. Glass
needs the pixels behind the material. Capturing the whole window for
either purpose would include controls, overlay content and the
effects that consume those pixels.

## Decision

Expose `UiSceneEffects` for ambient light and one scene-sized bloom
composite. The host can supply a separate, aligned item with emissive
content. Use a reduced-resolution capture and a separable blur in two
passes. Keep the pass count and texture size cap internal. Assign
resolution on commit and keep intensity and radius live.

Share glass and signal materials between panel and dialog frames.
Sample an explicitly supplied backdrop that excludes the frame.
Use a bounded capture around the frame for refraction, blur,
dispersion and pointer-driven parallax. Fall back to the translucent
tint when transparency has been requested and capture is unavailable.
Effects Off uses the ordinary frame.

Let hosts trigger the event-based effects on the relevant surface.
Reuse that surface's rolling-band clock for continuous interference.
Reduced Motion suppresses drift, parallax, interference and scan
sweep. Ambient light, bloom, glass and stable noise remain available.

## Consequences

Hosts choose the scene composition order, the emission sources and
the pointer input. Only visible views in a supported profile load
optional passes. These effects remain behind control content.
The shaders use bounded values and live texture sizes determined
by their Loader. Target-hardware frame cost and composited contrast
are part of the shared effect acceptance checks.
