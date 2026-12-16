#version 440
// Panel CRT overlay: the light, panel-wide share of the family CRT character
// over the WHOLE panel (header, labels, controls), so there is no hard break
// between "clean" controls and distorted signal surfaces.
// No source texture, no layer: the overlay only adds light (rgb with alpha 0)
// or darkens (alpha) in premultiplied alpha; controls are never displaced.
// Rolling band, scanlines, tears and the scan beam use SCENE coordinates, the
// same as surface.frag, so they continue seamlessly into the signal surfaces.

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    float sceneY;     // scene y of the panel top (logical px)
    float sceneH;     // scene height (logical px)
    float time;
    float chamfer;    // panel corner cut (top-left / bottom-right)
    float scan;
    float scanPitch;
    float roll;
    float rollSpeed;
    float rollWidth;
    float hsync;      // tear glints (amount)
    float hsyncRate;
    float idle;       // permanent interference: faint broken lines
    float flicker;
    float beam;
    float beamPeriod;
    float mask;
    float grain;
    float grainSize;
    vec4 tint;
};

const float PI = 3.14159265;

float hash(vec2 p)
{
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void main()
{
    vec2 p = qt_TexCoord0 * itemSize;
    float sy = sceneY + p.y;
    float aa = length(fwidth(p)) + 1e-4;
    float cut1 = (p.x + p.y) - chamfer;
    float cut2 = ((itemSize.x - p.x) + (itemSize.y - p.y)) - chamfer;
    float shape = clamp(min(cut1, cut2) / (aa * 1.4142) + 0.5, 0.0, 1.0);

    vec3 light = vec3(0.0);
    float dark = 0.0;

    if (scan > 0.001) {
        float sl = 0.5 - 0.5 * cos(2.0 * PI * sy / max(scanPitch, 1.0));
        dark += scan * 0.9 * sl * sl;
        light += tint.rgb * scan * 0.3 * (1.0 - sl);
    }

    if (roll > 0.001) {
        float w = max(rollWidth, 0.02);
        float by = (fract(time * rollSpeed) * (1.0 + 2.0 * w) - w) * sceneH;
        float d = (sy - by) / (w * sceneH);
        float env = exp(-d * d * 3.0);
        light += tint.rgb * roll * env * 0.3;
        dark -= dark * env * 0.5;          // the band washes the line structure out a little
    }

    if (hsync > 0.001) {   // same slots as surface.frag: a tear there glints here
        float slot = floor(time * 8.0);
        if (hash(vec2(slot, 3.1)) < hsyncRate / 8.0) {
            float y0 = hash(vec2(slot, 5.7)) * sceneH;
            float h = 4.0 + hash(vec2(slot, 9.2)) * 16.0;
            float t = (sy - y0) / h;
            if (t >= 0.0 && t <= 1.0)
                light += tint.rgb * hsync * 0.05 * (1.0 - t) * step(0.3, hash(vec2(floor(p.x / 6.0), slot)));
        }
    }

    if (idle > 0.001) {    // faint broken interference lines
        float frame = floor(time * 12.0);
        float row = floor(sy / 2.0);
        float on = step(0.985, hash(vec2(row, frame)));
        light += tint.rgb * idle * 0.06 * on * hash(vec2(floor(p.x / 9.0), row + frame));
    }

    if (beam > 0.001) {
        float ph = fract(time / max(beamPeriod, 0.5));
        float runT = 0.45;
        if (ph < runT) {
            float by = ph / runT * (sceneH + 30.0) - 10.0;
            float d = sy - by;
            float line = exp(-d * d * 0.5) + (d < 0.0 ? exp(d / 22.0) * 0.3 : 0.0);
            light += tint.rgb * beam * 0.25 * line;
        }
    }

    if (mask > 0.001) {    // aperture grille: one dark column of three, slot rows
        float col = mod(floor(gl_FragCoord.x), 3.0);
        float gap = mod(floor(gl_FragCoord.y), 4.0) < 0.5 ? 1.0 : 0.0;
        dark += mask * (col < 0.5 ? 0.35 : 0.0) + mask * 0.2 * gap;
        light += tint.rgb * mask * 0.05 * (col > 1.5 ? 1.0 : 0.0);
    }

    if (grain > 0.001) {
        float g = hash(floor(p / max(grainSize, 0.5)) + 0.37) - 0.5;
        dark += max(-g, 0.0) * grain * 0.6;
        light += tint.rgb * max(g, 0.0) * grain * 0.25;
    }

    if (flicker > 0.001) {
        float f = hash(vec2(floor(time * 30.0), 0.7)) - 0.5;
        dark += max(-f, 0.0) * flicker * 0.5;
        light += tint.rgb * max(f, 0.0) * flicker * 0.25;
    }

    dark = clamp(dark, 0.0, 0.5);
    fragColor = vec4(light, dark) * shape * qt_Opacity;
}
