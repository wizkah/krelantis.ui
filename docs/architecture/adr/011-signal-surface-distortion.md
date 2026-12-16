# ADR 011 · Signal surface distortion

**Status:** Accepted

## Context

Flicker and interference affect the image emitted by an instrument or
event list. A background material can show a highlight but cannot
shift the pixels of the signal when an error arrives.

## Decision

Provide a signal surface whose content can be captured in an optional
Qt Quick layer. Render red idle interference, flicker and the
error-triggered displacement in one shader. Scope the layer to the
instrument content. Keep controls and ordinary labels outside the layer.
The host calls `triggerAlert()` when its signal enters an error state.

The existing family policy supplies strength and enablement. Continuous
effects run only while the surface is visible on a supported renderer.
An error-only configuration starts its layer for the duration of a burst.
Reduced Motion suppresses the three distortions.

## Consequences

Signal content retains its normal geometry and accessibility metadata.
Hosts supply the semantic error state separately from its visual cue.
The signal surface releases the layer when all three effects are absent.
The same boundary can be considered for further signal CRT effects.
