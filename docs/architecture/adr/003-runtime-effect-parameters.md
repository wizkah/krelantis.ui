# 003 – Runtime effect parameters

**Status:** Accepted

**Date:** 2026-12-06

## Context

Applications and the component gallery need to adjust effects while they are visible. Some changes update an existing effect. Others require the renderer to create or release resources.

## Decision

Make every public effect parameter configurable at runtime. Apply continuous changes on the next rendered frame when the effect is active. Apply policy changes at runtime and coalesce resource-intensive changes until the value is committed. Effects Off and Reduced Motion take precedence and preserve the requested settings for later use.

## Consequences

- The public API documents when each parameter takes effect. Renderer internals stay private.
- The gallery verifies live updates, committed changes and policy precedence using the public interface. See the [runtime and quality scenarios](../Architecture.md#update-effect-parameters-at-runtime).
