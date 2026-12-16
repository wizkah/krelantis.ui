# 005 – Shared panel and dialog materials

**Status:** Accepted

**Date:** 2026-12-07

## Context

Panels and modal dialogs use the same static chamfered frame. Hosts need
a common runtime effect profile and a separate motion preference.
Qt Quick's software renderer must preserve the frame and control
behaviour. Refraction requires an explicit scene texture that excludes
the overlay.

## Decision

Attach an optional shareable `EffectSettings` object to each theme.
Gate the shared material on the profile, window visibility and QShader
support. Bake the shader assets into the QML module. Panels and dialogs
composite their effects beneath their content. Cinematic uses one
offscreen layer for its static procedural glow. A dialog can opt into a
separate capture limited to its own footprint by supplying a scene item.

Follow [ADR 003](003-runtime-effect-parameters.md) for live uniforms,
motion and committed resource changes. The Gallery commits the glow
texture size on pointer release. Lifecycle decisions and render resource
objects remain internal to the library.

## Consequences

- Hosts can share preferences across themes or assign them per window.
  The static path is the default.
- Software rendering and Effects Off avoid shader items, captures and
  decorative animation. Reduced Motion allows static resources on a
  supported backend.
- An effects-enabled dialog needs an explicit source to refract
  anything in the scene. The source must exclude the dialog and overlay.
- The reference implementation uses procedural glow. Scene-wide
  emission bloom needs its own resource and performance measurements.
