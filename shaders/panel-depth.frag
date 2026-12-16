#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    vec2 sceneOrigin;
    float header;
    float chamfer;
    float depth;
    float gridPitch;
    vec2 farShift;
    vec2 middleShift;
    vec4 gridTint;
    vec4 plateTint;
    vec4 rimTint;
} parameters;

void main()
{
    vec2 point = qt_TexCoord0 * parameters.itemSize;
    vec2 opposite = parameters.itemSize - point;
    float cut = min(point.x + point.y, opposite.x + opposite.y) - parameters.chamfer;
    float inside = smoothstep(0.0, 1.0, cut) * step(parameters.header, point.y)
                 * step(point.y, parameters.itemSize.y - parameters.chamfer);

    vec2 cell = (point + parameters.sceneOrigin + parameters.farShift) / parameters.gridPitch + 0.5;
    vec2 lines = abs(fract(cell + 0.5) - 0.5) * parameters.gridPitch;
    float grid = 1.0 - smoothstep(0.0, 0.65, min(lines.x, lines.y));
    float bodyHeight = max(1.0, parameters.itemSize.y - parameters.header - parameters.chamfer);
    float fog = clamp((point.y - parameters.header) / (bodyHeight * 0.6), 0.0, 1.0);
    vec4 farLayer = parameters.gridTint * grid * fog * 0.144;

    vec2 plate = point - vec2(14.0, parameters.header + 22.0) - parameters.middleShift;
    vec2 plateSize = vec2(parameters.itemSize.x - 28.0, bodyHeight - 30.0);
    vec2 plateEdges = min(plate, plateSize - plate);
    float edge = min(plateEdges.x, plateEdges.y);
    float fade = clamp(plate.y / max(1.0, plateSize.y), 0.0, 1.0);
    float margin = step(0.0, edge);
    float rim = (1.0 - smoothstep(0.0, 1.0, edge)) * step(0.35, fade);
    vec4 middleLayer = margin * (parameters.plateTint * fade * 0.16 + parameters.rimTint * rim * 0.22);
    fragColor = (middleLayer + farLayer * (1.0 - middleLayer.a))
              * (min(parameters.depth, 1.5) * inside * parameters.qt_Opacity);
}
