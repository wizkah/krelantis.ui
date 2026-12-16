# ADR 009 · Additive bloom and streak

**Status:** Accepted

## Context

Instrument text needs a bright core and horizontal light beyond the
glyphs. A halo composited behind opaque glyphs cannot brighten them.
Stretching a general blur also spreads dim areas.

## Decision

Draw emissive text at native resolution. Sample its glyphs in a padded,
reduced-resolution emission mask. Share the scene bloom renderer with
local emitters. It applies a separable Gaussian with a 3:1 horizontal
to vertical radius ratio and adds the light over the scene or glyphs.
Local bloom takes radius, hardness and gain from the colour family.

For blue headings and large readouts, sample the same mask in a separate
highlight-weighted horizontal pass. The host can switch this streak
off independently. The pass is stationary and remains available under
Reduced Motion. Effects Off and the software renderer release the
optional resources.

## Consequences

The committed bloom resolution applies to the emission and blur
textures while the text keeps its native geometry. The streak reuses
the emission mask and adds a draw pass without a third texture.
Bright cores and horizontal spread are checked using sampled pixels.
Composited contrast and frame cost remain target-hardware acceptance
checks.
