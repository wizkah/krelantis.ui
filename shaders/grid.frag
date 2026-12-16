#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec3 frameGeometry;
    vec2 origin;
    vec3 lineParameters;
    float majorEvery;
    vec4 tint;
} parameters;

void main()
{
    vec2 point = qt_TexCoord0 * parameters.frameGeometry.xy;
    vec2 cells = (point + parameters.origin - 0.5) / parameters.lineParameters.x;
    vec2 nearestLine = floor(cells + 0.5);
    vec2 distance = abs(cells - nearestLine) * parameters.lineParameters.x;
    vec2 pixelSize = max(fwidth(point), vec2(0.001));
    vec2 major = vec2(0.0);
    if (parameters.majorEvery > 0.0)
        major = vec2(1.0) - step(vec2(0.5), mod(nearestLine, parameters.majorEvery));
    vec2 halfWidth = mix(vec2(0.35), vec2(0.5), major);
    // Intersect the line and pixel intervals for coverage at fractional scales.
    vec2 covered = clamp((halfWidth + pixelSize * 0.5 - distance) / pixelSize, 0.0, 1.0);
    covered = min(covered, 2.0 * halfWidth / pixelSize);
    vec2 alpha = covered * mix(parameters.lineParameters.yy, parameters.lineParameters.zz, major);
    float inside = 1.0;
    if (parameters.frameGeometry.z > 0.0) {
        vec2 opposite = parameters.frameGeometry.xy - point;
        float edge = min(min(point.x, point.y), min(opposite.x, opposite.y));
        float diagonal = min(point.x + point.y, opposite.x + opposite.y);
        inside = step(1.0, edge) * step(parameters.frameGeometry.z + 2.0, diagonal);
    }
    fragColor = parameters.tint * ((alpha.x + alpha.y - alpha.x * alpha.y) * inside * parameters.qt_Opacity);
}
