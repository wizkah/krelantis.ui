#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(binding = 1) uniform sampler2D source;

layout(std140, binding = 0) uniform Parameters {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    float idle;
    float alert;
    float flicker;
    float time;
    vec4 crt; // HSync, scan beam, shadow mask, chromatic fringing
    float hsyncRate;
    float syncBurst;
    float beamPeriod;
    float rasterFront;
    float grain;
    float grainSize;
    vec4 tint;
    vec4 backing;
    vec2 windowSpan;
    vec4 rasterLines;  // Scanline strength and pitch, rolling band strength and width
    float rollSpeed;
} parameters;

float hash(vec2 point)
{
    point = fract(point * vec2(123.34, 456.21));
    point += dot(point, point + 45.32);
    return fract(point.x * point.y);
}

void main()
{
    vec2 point = qt_TexCoord0 * parameters.itemSize;
    float sceneY = parameters.windowSpan.x + point.y;
    float sceneHeight = max(parameters.windowSpan.y, 1.0);
    const float density = 2.4;
    float displacement = 0.0;
    if (parameters.alert + parameters.idle > 0.001) {
        float frame = floor(parameters.time * (parameters.alert > 0.001 ? 24.0 : 12.0));
        float row = floor(point.y * density / 2.0);
        float block = floor(point.y * density / 18.0);
        float burst = step(parameters.alert > 0.001 ? 0.78 : 0.95, hash(vec2(block, frame)));
        float jitter = hash(vec2(row, frame)) - 0.5;
        float shift = (hash(vec2(block, frame + 7.0)) - 0.5) * 2.0;
        displacement = parameters.alert * (jitter * 0.5 + burst * shift)
                     + parameters.idle * (jitter * 0.6 + burst * shift * 1.5);
    }

    if (parameters.crt.x > 0.0) {
        float slot = floor(parameters.time * 8.0);
        float tear = step(hash(vec2(slot, 3.1)), parameters.hsyncRate / 8.0);
        float start = hash(vec2(slot, 5.7)) * sceneHeight;
        float tearHeight = 4.0 + hash(vec2(slot, 9.2)) * 16.0;
        if (parameters.syncBurst > 0.0) {
            tear = parameters.syncBurst * 2.5;
            start = parameters.windowSpan.x + parameters.itemSize.y * 0.32;
        }
        float relativeY = (sceneY - start) / tearHeight;
        if (relativeY >= 0.0 && relativeY <= 1.0) {
            float direction = hash(vec2(slot, 1.3)) < 0.5 ? -1.0 : 1.0;
            displacement += direction * parameters.crt.x * tear * (1.0 - relativeY)
                          * (0.6 + 0.4 * hash(vec2(floor(point.y / 2.0), slot)));
        }
    }

    float band = 0.0;
    if (parameters.rasterLines.z > 0.0) {
        float width = max(parameters.rasterLines.w, 0.02);
        float center = (fract(parameters.time * parameters.rollSpeed) * (1.0 + 2.0 * width) - width) * sceneHeight;
        float distance = (sceneY - center) / (width * sceneHeight);
        band = exp(-distance * distance * 3.0);
        displacement += parameters.rasterLines.z * band * 5.0 * sin(point.y * 0.35 + parameters.time * 3.0);
    }
    vec2 uv = qt_TexCoord0 + vec2(displacement / max(parameters.itemSize.x, 1.0), 0.0);
    vec4 signal = texture(source, uv);
    if (parameters.crt.w > 0.0) {
        vec2 shift = vec2(parameters.crt.w / max(parameters.itemSize.x, 1.0), 0.0);
        vec4 red = texture(source, uv + shift);
        vec4 blue = texture(source, uv - shift);
        signal = vec4(red.r, signal.g, blue.b, max(signal.a, max(red.a, blue.a)));
    }
    if (parameters.alert > 0.001) {
        float band = 0.5 + 0.5 * sin(point.y * 0.8 * density - parameters.time * 14.0);
        signal.rgb *= 1.0 - 0.21 * band * smoothstep(0.0, 0.5, parameters.alert);
    }
    if (parameters.rasterLines.z > 0.0)
        signal.rgb += (signal.rgb * 1.4 + parameters.tint.rgb * 0.22) * parameters.rasterLines.z * band;
    if (parameters.rasterLines.x > 0.0) {
        float line = 0.5 - 0.5 * cos(6.2831853 * sceneY / max(parameters.rasterLines.y, 1.0));
        signal.rgb *= 1.0 - parameters.rasterLines.x * 1.8 * line * line;
        signal.rgb += parameters.tint.rgb * parameters.rasterLines.x * 0.45 * (1.0 - line);
    }
    if (parameters.crt.y > 0.0) {
        float phase = fract(parameters.time / parameters.beamPeriod);
        if (phase < 0.45) {
            float beam = sceneY - (phase / 0.45 * (sceneHeight + 30.0) - 10.0);
            float light = exp(-0.5 * beam * beam) + (beam < 0.0 ? 0.3 * exp(beam / 22.0) : 0.0);
            signal.rgb += (signal.rgb * 1.2 + parameters.tint.rgb * 0.35) * light * parameters.crt.y;
        }
    }
    if (parameters.rasterFront >= 0.0) {
        float rowHeight = max(parameters.rasterLines.y, 2.0) * 2.0;
        float front = parameters.rasterFront * (parameters.itemSize.y + rowHeight);
        float built = step(floor(point.y / rowHeight) * rowHeight, front - rowHeight);
        signal = mix(parameters.backing, signal, mix(0.06, 1.0, built));
        float lead = exp(-0.15 * pow(point.y - front, 2.0));
        float fresh = built * exp(-(front - point.y) / 26.0);
        signal.rgb += signal.rgb * 0.8 * fresh + parameters.tint.rgb * 0.6 * lead;
    }
    if (parameters.crt.z > 0.0) {
        float column = mod(floor(gl_FragCoord.x), 3.0);
        vec3 grille = vec3(column < 0.5, abs(column - 1.0) < 0.5, column > 1.5);
        float gap = mod(floor(gl_FragCoord.y), 4.0) < 0.5 ? 0.6 : 1.0;
        signal.rgb *= mix(vec3(1.0), 0.45 + 1.65 * grille, parameters.crt.z)
                    * mix(1.0, gap, parameters.crt.z * 2.0);
    }
    float brightness = 2.0 * hash(vec2(floor(parameters.time * 30.0), 0.7)) - 1.0;
    signal.rgb *= 1.0 + parameters.flicker * brightness;
    if (parameters.grain > 0.001) {
        float luminance = max(max(signal.r, signal.g), signal.b);
        float grain = hash(floor(point / max(parameters.grainSize, 0.5)) + 0.37) - 0.5;
        signal.rgb = max(signal.rgb + grain * parameters.grain * smoothstep(0.12, 0.7, luminance) * 2.0, vec3(0.0));
    }
    fragColor = signal * parameters.qt_Opacity;
}
