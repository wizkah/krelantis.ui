#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec3 frameGeometry;
    vec4 tint;
} parameters;

void main()
{
    vec2 size = parameters.frameGeometry.xy;
    vec2 point = qt_TexCoord0 * size;
    vec2 opposite = size - point;
    float edge = min(min(point.x, point.y), min(opposite.x, opposite.y));
    float diagonal = min(point.x + point.y, opposite.x + opposite.y);
    // Fade before the frame so filtering the low-resolution texture preserves its outline.
    float inside = smoothstep(6.0, 14.0, edge)
                 * smoothstep(8.0, 18.0, diagonal - parameters.frameGeometry.z);
    float distanceFromLight = length((qt_TexCoord0 - vec2(0.85, 0.2)) * vec2(1.1, 1.0));
    float glow = 1.0 - smoothstep(0.0, 0.72, distanceFromLight);
    fragColor = parameters.tint * (0.05 * glow * inside * parameters.qt_Opacity);
}
