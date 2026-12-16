#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 offset;
    float gain;
    bool additive;
    vec4 tint;
    float tintMix;
    float hardness;
} parameters;

vec4 sampleEmission(vec2 point)
{
    if (any(lessThan(point, vec2(0.0))) || any(greaterThan(point, vec2(1.0))))
        return vec4(0.0);
    return texture(source, point);
}

vec4 gaussian(vec2 point, vec2 extent)
{
    const float weights[7] = float[7](1.0, 0.923, 0.726, 0.487, 0.278, 0.135, 0.056);
    vec4 light = sampleEmission(point);
    for (int tap = 1; tap <= 6; ++tap) {
        vec2 delta = extent * (float(tap) / 6.0);
        light += weights[tap] * (sampleEmission(point - delta) + sampleEmission(point + delta));
    }
    return light / 6.21;
}

void main()
{
    vec2 point = qt_TexCoord0;
    vec4 light = gaussian(point, parameters.offset);
    if (parameters.additive) {
        if (parameters.hardness > 0.0) {
            float peak = max(light.r, max(light.g, light.b));
            float shape = pow(clamp(peak, 0.0, 1.0), 1.0 + 2.0 * parameters.hardness)
                          / max(peak, 0.0001);
            light *= shape * (1.0 + 1.5 * parameters.hardness);
        }
        light = vec4(mix(light.rgb, parameters.tint.rgb * light.a, parameters.tintMix), 0.0);
    }
    fragColor = light * (parameters.gain * parameters.qt_Opacity);
}
