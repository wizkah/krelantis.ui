# 001 – Component library and gallery

**Status:** Accepted

**Date:** 2026-12-06

## Context

Several applications need the same visual language, interactive controls and rendering policies. The library needs its own release and test surface. The need for separately released libraries will become clearer once consumers exist.

## Decision

Keep the components, design system, effects and component gallery in the krelantis::ui repository. Ship the library as a reusable Qt Quick module and build the gallery as a separate consumer. Keep optional capabilities isolated. Split build targets when they have different dependencies and consider a repository split when a capability needs independent ownership or releases.

## Consequences

- The gallery exercises the public API and shared resources that applications receive.
- Consumers can use the 2D controls without bundling the gallery or the 3D renderer.
- Early work can focus on one component end to end and validate the package before expanding the catalogue.
