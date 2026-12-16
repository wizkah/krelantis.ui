#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec3 frameGeometry;
    float refractionStrength;
    float blurRadius;
    float dispersion;
    vec2 parallax;
    float transmission;
    float captureMargin;
    float edgeRefraction;
    float materialFinish;
    vec4 tint;
} parameters;

vec4 sampleGlass(vec2 center, vec2 blur)
{
    if (parameters.blurRadius <= 0.0)
        return texture(source, center);
    vec2 diagonal = blur * 0.66;
    return 0.24 * texture(source, center)
        + 0.11 * (texture(source, center + vec2(blur.x, 0.0))
                + texture(source, center - vec2(blur.x, 0.0))
                + texture(source, center + vec2(0.0, blur.y))
                + texture(source, center - vec2(0.0, blur.y)))
        + 0.08 * (texture(source, center + diagonal)
                + texture(source, center - diagonal)
                + texture(source, center + vec2(diagonal.x, -diagonal.y))
                + texture(source, center + vec2(-diagonal.x, diagonal.y)));
}

void main()
{
    vec2 size = parameters.frameGeometry.xy;
    vec2 point = qt_TexCoord0 * size;
    vec2 opposite = size - point;
    float edge = min(min(point.x, point.y), min(opposite.x, opposite.y));
    float diagonal = min(point.x + point.y, opposite.x + opposite.y);
    float inside = smoothstep(2.0, 9.0, edge)
                 * smoothstep(2.0, 10.0, diagonal - parameters.frameGeometry.z);
    vec2 captureSize = size + 2.0 * parameters.captureMargin;
    vec2 offset = sin(point.yx * vec2(0.075, 0.043)) * (6.0 * parameters.refractionStrength);
    vec2 edges = min(point, opposite);
    vec2 inward = edges.x < edges.y ? vec2(sign(size.x * 0.5 - point.x), 0.0)
                                   : vec2(0.0, sign(size.y * 0.5 - point.y));
    float rim = (1.0 - smoothstep(3.0, 22.0, min(edge, diagonal - parameters.frameGeometry.z)))
              * inside;
    offset += inward * rim * parameters.edgeRefraction;
    vec2 center = (point + parameters.captureMargin + offset + parameters.parallax) / captureSize;
    vec2 blur = parameters.blurRadius / captureSize;
    vec4 background = sampleGlass(center, blur);
    if (parameters.dispersion > 0.0) {
        vec2 shift = vec2(parameters.dispersion / captureSize.x, 0.0);
        vec4 red = sampleGlass(center + shift, blur);
        vec4 blue = sampleGlass(center - shift, blur);
        background = vec4(red.r, background.g, blue.b, max(background.a, max(red.a, blue.a)));
    }
    float transmission = max(parameters.transmission, 0.05 * parameters.refractionStrength);
    float edgeTransmission = rim * parameters.edgeRefraction * 0.12;
    vec4 refraction = background * max(transmission * inside, edgeTransmission);
    float highlight = (0.3 + 0.7 * (1.0 - qt_TexCoord0.y)) * rim * parameters.materialFinish * 0.13;
    fragColor = (refraction + parameters.tint * highlight * (1.0 - refraction.a)) * parameters.qt_Opacity;
}
