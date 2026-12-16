#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    float tapStep;
    float softness;
    float gain;
    vec4 tint;
    float tintMix;
} parameters;

vec3 sharpStreak(vec2 point)
{
    vec3 highlights = vec3(0.0);
    float totalWeight = 0.0;
    for (int tap = -20; tap <= 20; ++tap) {
        float weight = exp(-abs(float(tap)) * 0.16);
        vec3 sampleColor = texture(source, point + vec2(parameters.tapStep * float(tap), 0.0)).rgb;
        float peak = max(sampleColor.r, max(sampleColor.g, sampleColor.b));
        highlights += sampleColor * (peak * peak * weight);
        totalWeight += weight;
    }
    return highlights / totalWeight;
}

vec3 softStreak(vec2 point)
{
    const float weights[7] = float[7](1.0, 0.923, 0.726, 0.487, 0.278, 0.135, 0.056);
    vec3 spill = vec3(0.0);
    vec2 spread = vec2(0.0, parameters.softness);
    for (int tap = -6; tap <= 6; ++tap) {
        vec2 samplePoint = point + vec2(parameters.tapStep * float(tap) * (20.0 / 6.0), 0.0);
        vec3 sampleColor = 0.50 * texture(source, samplePoint).rgb
                         + 0.25 * texture(source, samplePoint - spread).rgb
                         + 0.25 * texture(source, samplePoint + spread).rgb;
        spill += weights[abs(tap)] * sampleColor;
    }
    return spill / 6.21;
}

void main()
{
    vec3 highlights = parameters.softness > 0.0 ? softStreak(qt_TexCoord0) : sharpStreak(qt_TexCoord0);
    float peak = max(highlights.r, max(highlights.g, highlights.b));
    vec3 light = mix(highlights, parameters.tint.rgb * peak, parameters.tintMix);
    fragColor = vec4(light * (parameters.gain * parameters.qt_Opacity), 0.0);
}
