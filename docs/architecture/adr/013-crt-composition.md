# ADR 013 · CRT composition

**Status:** Accepted

## Context

The family CRT effects need a continuous pattern across a panel and its
signal displays. Instrument text and controls must retain their geometry.
Phosphor afterglow should follow the changing trace in a chart with a grid.

## Decision

Use the signal layer for displacement, raster build and colour fringing.
When the host supplies a trace as the persistence source, capture it in
the recursive afterglow pass and composite the result within the signal
layer. A change to the persistence key starts a short capture interval.

Render the panel CRT as a texture-free light and darkening pass above
the foreground. Share window coordinates and an animation clock with
signal displays. Restrict panel rendering to the family effects that
can be applied without sampling foreground pixels.

## Consequences

Scanlines, rolling band, HSync glints and the scan beam use a shared
phase. Panel widgets retain their hit geometry. The clock stops when
its final animated surface becomes inactive. The software renderer
uses the original content. Target-hardware measurements of combined
effects remain part of acceptance.
