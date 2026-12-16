# ADR 008 · Emissive text

**Status:** Superseded by [ADR 009](009-additive-bloom-and-streak.md)

## Context

Opaque surfaces can cover an ambient scene bloom composite. Headings
and instrument values need a halo directly around their glyphs, while
the application must retain the text layout and readable glyphs.

## Decision

Treat headings and values as opt-in bloom emitters through the
shared host policy. Sample each visible emitting text item at
native resolution with a padded local texture. Composite the halo
behind that item's glyphs. The same intensity and radius drive local
and scene bloom. The scene resolution setting only affects the
scene buffers described in [ADR 007](007-scene-emission-and-glass.md).
Release the local textures when the profile, visibility or backend
disables bloom.

## Consequences

Text emits even when an opaque panel sits above the scene. Native
layout and accessibility stay independent of the halo. Each active
label uses a padded source texture and two directional blur passes,
with the final pass also compositing the glyph. The number of
visible emitters is part of the target-hardware cost check.
