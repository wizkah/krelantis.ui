# ADR 017 · Vector symbols and a target size token

**Status:** Accepted

## Context

Hosts on phones and in the browser need symbols in buttons and navigation
and controls that are large enough for touch. The compact sizes suit the
existing desktop hosts and must not change. An icon font or image files
would add downloads and would not follow the theme colours by themselves.

## Decision

Draw symbols from path data on a 24 x 24 grid with Qt Quick Shapes. Ship a
small general set and accept path data from the host for domain-specific
symbols. Add one theme role, `minimumTargetSize`, that raises the height of
every interactive control and defaults to zero.

Keep the content item of `UiButton` a `Text` with the symbol as its child,
because hosts set text properties such as `textFormat` on it.

## Consequences

A host switches to touch sizes in one place. New interactive controls have
to respect the role. Symbols need no image files or extra downloads. Each
one is a separate shape, so long lists with many symbols need measuring on
the target device.
