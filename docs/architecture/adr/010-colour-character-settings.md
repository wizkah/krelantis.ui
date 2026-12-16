# ADR 010 · Colour character settings

**Status:** Accepted

## Context

Several effects share a rendering mechanism but express different
visual behaviours in each colour family. Hosts need to change the
strength or an individual effect without resetting other families.
Character effects must follow the existing profile and motion policy.

## Decision

Store supported effects and their maximum strengths with the family
tokens. Expose one strength and family-scoped overrides through
`EffectSettings`. Hosts can choose a supported effect and persist
their overrides. Renderers resolve the profile, override and strength
before requesting their effect.

Use the existing material shader for grain, depth and timed signal
effects. The current frame clock serves the continuous green pulse.
A single event animation drives the lock flash, measuring line, focus
sweep and contrast pulse when requested. Edge refraction and the
violet material finish use the existing optional backdrop capture.
Streak retains its independent bloom switch.

## Consequences

The settings and shader resources stay independent of host interaction.
Hidden and unsupported views release decorative effects through the
existing material loaders. Reduced Motion suppresses moving effects
and lets a green lock event use a stationary fade. Effect costs and
contrast with several effects enabled are part of the shared
acceptance checks.
