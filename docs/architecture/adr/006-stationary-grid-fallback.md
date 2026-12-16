# ADR 006 · Stationary grid fallback

**Status:** Accepted

## Context

Hosts can opt into a grid as part of the window and panel backgrounds.
They need the same alignment and control behaviour when rendering with
Qt Quick software or the Effects Off profile. The existing effect
policy uses the static 2D appearance in both cases.

## Decision

Share one internal grid material between the public scene grid and the
panel and dialog frames. Scene alignment uses logical window
coordinates and panel anchoring uses frame coordinates. Expose host
preferences through `EffectSettings`.

Treat an enabled stationary grid as part of the static appearance.
Use a cached Canvas for explicit static mode and for GPU mode when
the current profile or backend excludes shaders. On a supported
backend, GPU mode uses a procedural shader without an intermediate
texture. Load only the active renderer.

## Consequences

The host can keep a static grid in Effects Off and turn the grid off
independently. Reduced Motion leaves the requested grid stationary.
The Canvas repaints when grid inputs change or the surface moves or
resizes. The scene-aligned path requires translation-only positioning
between a grid surface and the window. The two paths share alignment
and settings, with coverage determined by their respective renderers.
