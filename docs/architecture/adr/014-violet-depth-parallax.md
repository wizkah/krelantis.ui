# ADR 014 · Violet depth parallax

**Status:** Accepted

## Context

A single moving grid gives Violet depth only one plane and can be
obscured by the glass capture. The panel body, scenery and frame need
different movement rates to reproduce the depth effect.

## Decision

Draw the far grid and translucent middle plate above the glass with
one texture-free shader. Derive their offsets and the panel body's
translation from the same normalized pointer input and Violet depth
strength. Keep the title, header controls and frame fixed. Keep the
Violet distance separate from the ambient and glass distance.

## Consequences

The render pass follows the panel's existing visibility and effect
policy. Reduced Motion centres all three planes. The content keeps
ordinary Qt Quick hit testing under its translation. The software
renderer uses the static panel.
