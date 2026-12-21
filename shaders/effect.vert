#version 440
// Pass-through vertex stage for the effects that need GLSL ES 3.00 on WebGL 2
// (derivatives, array constructors). Qt's default ShaderEffect vertex shader has
// no 300es variant, and both stages of a program must use the same version.

layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;
layout(location = 0) out vec2 qt_TexCoord0;

layout(std140, binding = 0) uniform Transform {
    mat4 qt_Matrix;
    float qt_Opacity;
} transform;

void main()
{
    qt_TexCoord0 = qt_MultiTexCoord0;
    gl_Position = transform.qt_Matrix * qt_Vertex;
}
