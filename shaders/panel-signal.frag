#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec3 frameGeometry;
    float scanlineStrength;
    float scanlineSpacing;
    float bandStrength;
    float phase;
    vec4 tint;
    float noiseStrength;
    float noisePhase;
    float eventNoiseStrength;
    vec2 interferenceAmounts;
    float interferenceTime;
    float eventProgress;
    float sweepPosition;
    float sweepStrength;
    float continuousSweepStrength;
    float continuousSweepPosition;
    vec3 characterSurface; // grain, pulse, lock
    vec3 characterEvent;   // measure, focus sweep, contrast pulse
    float grainSize;
} parameters;

float noiseAt(vec2 point)
{
    return fract(sin(dot(point, vec2(12.9898, 78.233))) * 43758.5453);
}

float noiseGrain(vec2 point, float phase)
{
    return noiseAt(floor(point) + vec2(phase * 17.0, phase * 31.0)) * 0.55;
}

float interferenceStripe(vec2 point, float width, float tick)
{
    float stripe = noiseAt(vec2(floor(point.y / 3.0), tick));
    float dropout = smoothstep(0.75, 0.95, stripe);
    float offset = noiseAt(vec2(stripe, tick)) * width;
    return dropout * step(offset * 0.8, point.x) * 0.075;
}

void main()
{
    vec2 size = parameters.frameGeometry.xy;
    vec2 point = qt_TexCoord0 * size;
    vec2 opposite = size - point;
    float edge = min(min(point.x, point.y), min(opposite.x, opposite.y));
    float diagonal = min(point.x + point.y, opposite.x + opposite.y);
    float inside = smoothstep(1.0, 2.0, edge)
                 * smoothstep(1.5, 3.0, diagonal - parameters.frameGeometry.z);

    float scanline = 1.0 - smoothstep(0.0, 0.35, fract(point.y / parameters.scanlineSpacing));
    float bandDistance = abs(fract(qt_TexCoord0.y - parameters.phase + 0.5) - 0.5);
    float band = 1.0 - smoothstep(0.0, 0.17, bandDistance);
    // The effect shares a background with the theme's secondary text.
    float strength = scanline * parameters.scanlineStrength * 0.045 + band * parameters.bandStrength;
    float focusShade = 0.0;
    if (parameters.noiseStrength > 0.0)
        strength += noiseGrain(point, parameters.noisePhase) * parameters.noiseStrength;
    if (parameters.eventNoiseStrength > 0.0)
        strength += noiseGrain(point, 37.0 + floor(parameters.eventProgress * 18.0)) * parameters.eventNoiseStrength;
    if (parameters.characterSurface.x > 0.0)
        strength += noiseAt(floor(point / parameters.grainSize)) * parameters.characterSurface.x * 0.7;
    float rim = 1.0 - smoothstep(1.0, 16.0, edge);
    strength += parameters.characterSurface.y * (0.06 + 0.15 * rim)
              + parameters.characterSurface.z * (0.07 + 0.35 * rim)
              + parameters.characterEvent.z * 0.32;
    if (parameters.interferenceAmounts.x > 0.0)
        strength += interferenceStripe(point, size.x, floor(parameters.interferenceTime * 18.0)) * parameters.interferenceAmounts.x;
    if (parameters.interferenceAmounts.y > 0.0)
        strength += interferenceStripe(point, size.x, floor(parameters.eventProgress * 18.0) + 37.0) * parameters.interferenceAmounts.y;
    if (parameters.continuousSweepStrength > 0.0 && parameters.continuousSweepPosition <= 1.0) {
        float bandWidth = min(60.0, size.x * 0.2);
        float scanX = mix(-bandWidth, size.x + bandWidth, parameters.continuousSweepPosition);
        float sweep = 1.0 - smoothstep(0.0, bandWidth, abs(point.x - scanX));
        strength += sweep * parameters.continuousSweepStrength * 0.13;
    }
    if (parameters.sweepPosition >= 0.0) {
        float bandWidth = min(60.0, size.x * 0.2);
        float scanX = mix(-bandWidth, size.x + bandWidth, parameters.sweepPosition);
        float sweep = 1.0 - smoothstep(0.0, bandWidth, abs(point.x - scanX));
        strength += sweep * parameters.sweepStrength * 0.13;
        float distanceToLine = abs(point.x - scanX);
        float tickWidth = mod(floor(point.y / 8.0), 4.0) < 1.0 ? 5.0 : 2.0;
        float tick = 1.0 - smoothstep(0.3, 1.2, mod(point.y, 8.0));
        float line = 1.0 - smoothstep(0.3, 1.3, distanceToLine);
        strength += max(line, tick * step(distanceToLine, tickWidth)) * parameters.characterEvent.x * 0.38;
        strength += sweep * parameters.characterEvent.y * 0.28;
        focusShade = parameters.characterEvent.y * (1.0 - sweep)
                   * sin(parameters.sweepPosition * 3.14159265) * 0.30;
    }
    vec4 light = parameters.tint * (strength * inside);
    light.a += focusShade * inside * (1.0 - light.a);
    fragColor = light * parameters.qt_Opacity;
}
