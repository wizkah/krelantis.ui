# ADR 015 · Independent signal effect groups

**Status:** Accepted

## Context

Event bursts and continuous signal texture run on different clocks.
A panel needs to support a triggered disturbance over continuous
noise while letting the host adjust either group independently.

## Decision

Add independent Event and Continuous master switches and settings for
interference, noise and the scan sweep. Composite both groups in the
existing panel signal pass. Drive Event effects from the existing
panel trigger and Continuous effects from the continuous clock.
Select the independent policy explicitly and retain the existing
mode values for consumers that use them.

## Consequences

Either group can be disabled or adjusted while the other runs.
The continuous clock runs when continuous motion is needed.
Reduced Motion keeps the continuous noise stationary.
