# ADR 016 · GLSL ES 3.00 variants for effects on WebGL 2

**Status:** Accepted

## Context

Qt Shader Tools bakes GLSL ES 1.00 by default. WebGL 2 rejects two
constructs in that language that the grid, panel CRT, bloom and streak
shaders use: screen-space derivatives and array constructors. Qt picks a
GLSL ES 3.00 variant when one is baked, but both stages of a program must
use the same version, and the default ShaderEffect vertex shader has none.

## Decision

Bake these four fragment shaders for GLSL 100es, 300es, 120 and 150,
together with a pass-through vertex shader of our own, and set that vertex
shader on every ShaderEffect that uses them. Leave the fragment code and
the other effects unchanged.

## Consequences

A ShaderEffect that uses one of these fragment shaders must also set
`vertexShader`. A new effect that needs GLSL ES 3.00 joins the same build
group. The Direct3D, Metal and Vulkan variants of the fragment shaders
are not affected.
