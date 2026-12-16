#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 tint;
    float intensity;
    vec2 drift;
    vec2 parallax;
} parameters;

void main()
{
    vec2 point = qt_TexCoord0 - parameters.parallax;
    float primary = distance(point, vec2(0.38, 0.20) + parameters.drift);
    float secondary = distance(point, vec2(0.86, 0.79) - parameters.drift);
    float light = 0.55 * (1.0 - smoothstep(0.0, 0.66, primary))
                + 0.30 * (1.0 - smoothstep(0.0, 0.42, secondary));
    fragColor = parameters.tint * (light * parameters.intensity * parameters.qt_Opacity);
}
