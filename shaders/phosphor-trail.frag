#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D current;
layout(binding = 2) uniform sampler2D previous;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    float decay;
} parameters;

void main()
{
    vec4 present = texture(current, qt_TexCoord0);
    vec4 residual = texture(previous, qt_TexCoord0) * parameters.decay;
    residual *= step(0.012, residual.a);
    fragColor = max(present, residual) * parameters.qt_Opacity;
}
