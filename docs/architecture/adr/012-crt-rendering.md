# ADR 012 · CRT rendering

**Status:** Superseded by [ADR 013](013-crt-composition.md)

## Context

CRT effects include modifications of the signal pixels, temporary
retention of a previous frame and a lighter coating across an entire
panel. The library needs to preserve input geometry and release the
optional resources when the active policy excludes effects.

## Decision

Use the signal surface layer for HSync, raster build, scan beam,
shadow mask and colour fringing. A separate recursive texture
accumulates phosphor afterglow beneath transparent signal content.
The host identifies new signal data by changing the persistence key.
Capture updates run briefly after changes, then stop as the trail
fades. A host event can trigger a sync loss or raster build.

Use a texture-free shader on the panel frame for the panel share.
The coating shades the frame beneath control content. It shares the
profile, CRT strength and motion policy with signal rendering. The
chromatic mask and fringing are stationary and remain available under
Reduced Motion.

## Consequences

Each colour family keeps its defined CRT character. The pipeline
loads only necessary passes. Visible static effects require no frame
clock. Profiles and visibility release signal layers and persistence
buffers. The extra passes still need target-hardware measurements in
the combined effects acceptance.
