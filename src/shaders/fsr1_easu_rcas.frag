#version 450

layout(location = 0) in vec2 vUV;
layout(location = 0) out vec4 outColor;

layout(set = 0, binding = 0) uniform sampler2D uCurrTex;
layout(set = 0, binding = 1) uniform sampler2D uPrevTex;

layout(push_constant) uniform PushConsts {
    vec2 inSize;
    vec2 invInSize;
    vec2 outSize;
    vec2 invOutSize;
    float rcasStrength;   // 0.0 = off, 0.55..0.95 = AMD RCAS peak sharpness
    float easuEnabled;    // > 0.5 = 12-tap EASU, else fast bilinear + RCAS
    float motionScale;
    float pad0;
} pc;

float lumaFast(vec3 c) {
    return c.g * 0.587 + c.r * 0.299 + c.b * 0.114;
}

vec3 fetchClamped(ivec2 p, ivec2 maxP) {
    return texelFetch(uCurrTex, clamp(p, ivec2(0), maxP), 0).rgb;
}

// Official AMD FSR 1.0 EASU directional gradient accumulator per 2x2 quad
void fsrEasuSet(inout vec2 dir, inout float len, vec2 pp, bool biS, bool biT, bool biU, bool biV,
                float lA, float lB, float lC, float lD, float lE) {
    float w = 0.0;
    if (biS) w = (1.0 - pp.x) * (1.0 - pp.y);
    if (biT) w = pp.x * (1.0 - pp.y);
    if (biU) w = (1.0 - pp.x) * pp.y;
    if (biV) w = pp.x * pp.y;

    float dc = lD - lC;
    float cb = lC - lB;
    float lenX = max(abs(dc), abs(cb));
    float dirX = lD - lB;
    dir.x += dirX * w;
    if (lenX > 1e-5) {
        lenX = clamp(abs(dirX) / lenX, 0.0, 1.0);
        lenX *= lenX;
        len += lenX * w;
    }

    float ec = lE - lC;
    float ca = lC - lA;
    float lenY = max(abs(ec), abs(ca));
    float dirY = lE - lA;
    dir.y += dirY * w;
    if (lenY > 1e-5) {
        lenY = clamp(abs(dirY) / lenY, 0.0, 1.0);
        lenY *= lenY;
        len += lenY * w;
    }
}

// Official AMD FSR 1.0 rational Lanczos2 tap accumulator
void fsrEasuTap(inout vec3 aC, inout float aW, vec2 off, vec2 dir, vec2 len2, float lob, float clp, vec3 c) {
    vec2 v;
    v.x = (off.x * dir.x) + (off.y * dir.y);
    v.y = (off.x * (-dir.y)) + (off.y * dir.x);
    v *= len2;
    float d2 = min(dot(v, v), clp);
    float wB = 0.4 * d2 - 1.0;
    float wA = lob * d2 - 1.0;
    wB *= wB;
    wA *= wA;
    wB = 1.5625 * wB - 0.5625;
    float w = wB * wA;
    aC += c * w;
    aW += w;
}

vec3 evalFsr1Easu(vec2 uv) {
    ivec2 iSize = ivec2(pc.inSize + 0.5);
    ivec2 maxP = max(iSize - ivec2(1), ivec2(0));

    vec2 pp = uv * pc.inSize - 0.5;
    vec2 fp = floor(pp);
    pp -= fp;
    ivec2 base = ivec2(fp);

    // 12-tap cross neighborhood:
    //    b c
    //  e f g h
    //  i j k l
    //    n o
    vec3 b = fetchClamped(base + ivec2( 0, -1), maxP);
    vec3 c = fetchClamped(base + ivec2( 1, -1), maxP);
    vec3 e = fetchClamped(base + ivec2(-1,  0), maxP);
    vec3 f = fetchClamped(base + ivec2( 0,  0), maxP);
    vec3 g = fetchClamped(base + ivec2( 1,  0), maxP);
    vec3 h = fetchClamped(base + ivec2( 2,  0), maxP);
    vec3 i = fetchClamped(base + ivec2(-1,  1), maxP);
    vec3 j = fetchClamped(base + ivec2( 0,  1), maxP);
    vec3 k = fetchClamped(base + ivec2( 1,  1), maxP);
    vec3 l = fetchClamped(base + ivec2( 2,  1), maxP);
    vec3 n = fetchClamped(base + ivec2( 0,  2), maxP);
    vec3 o = fetchClamped(base + ivec2( 1,  2), maxP);

    float bL = lumaFast(b);
    float cL = lumaFast(c);
    float eL = lumaFast(e);
    float fL = lumaFast(f);
    float gL = lumaFast(g);
    float hL = lumaFast(h);
    float iL = lumaFast(i);
    float jL = lumaFast(j);
    float kL = lumaFast(k);
    float lL = lumaFast(l);
    float nL = lumaFast(n);
    float oL = lumaFast(o);

    vec2 dir = vec2(0.0);
    float len = 0.0;
    fsrEasuSet(dir, len, pp, true,  false, false, false, bL, eL, fL, gL, jL);
    fsrEasuSet(dir, len, pp, false, true,  false, false, cL, fL, gL, hL, kL);
    fsrEasuSet(dir, len, pp, false, false, true,  false, fL, iL, jL, kL, nL);
    fsrEasuSet(dir, len, pp, false, false, false, true,  gL, jL, kL, lL, oL);

    float dirR = dot(dir, dir);
    if (dirR < (1.0 / 32768.0)) {
        dir = vec2(1.0, 0.0);
    } else {
        dir *= inversesqrt(dirR);
    }

    len = len * 0.5;
    len *= len;
    float stretch = dot(dir, dir) / (max(abs(dir.x), abs(dir.y)) + 1e-5);
    vec2 len2 = vec2(1.0 + (stretch - 1.0) * len, 1.0 - 0.5 * len);
    float lob = 0.5 + ((0.25 - 0.04) - 0.5) * len;
    float clp = 1.0 / lob;

    vec3 min4 = min(min(f, g), min(j, k));
    vec3 max4 = max(max(f, g), max(j, k));

    vec3 aC = vec3(0.0);
    float aW = 0.0;
    fsrEasuTap(aC, aW, vec2( 0.0, -1.0) - pp, dir, len2, lob, clp, b);
    fsrEasuTap(aC, aW, vec2( 1.0, -1.0) - pp, dir, len2, lob, clp, c);
    fsrEasuTap(aC, aW, vec2(-1.0,  0.0) - pp, dir, len2, lob, clp, e);
    fsrEasuTap(aC, aW, vec2( 0.0,  0.0) - pp, dir, len2, lob, clp, f);
    fsrEasuTap(aC, aW, vec2( 1.0,  0.0) - pp, dir, len2, lob, clp, g);
    fsrEasuTap(aC, aW, vec2( 2.0,  0.0) - pp, dir, len2, lob, clp, h);
    fsrEasuTap(aC, aW, vec2(-1.0,  1.0) - pp, dir, len2, lob, clp, i);
    fsrEasuTap(aC, aW, vec2( 0.0,  1.0) - pp, dir, len2, lob, clp, j);
    fsrEasuTap(aC, aW, vec2( 1.0,  1.0) - pp, dir, len2, lob, clp, k);
    fsrEasuTap(aC, aW, vec2( 2.0,  1.0) - pp, dir, len2, lob, clp, l);
    fsrEasuTap(aC, aW, vec2( 0.0,  2.0) - pp, dir, len2, lob, clp, n);
    fsrEasuTap(aC, aW, vec2( 1.0,  2.0) - pp, dir, len2, lob, clp, o);

    vec3 upscaled = clamp(aC / max(aW, 1e-5), min4, max4);

    // Fused AMD RCAS (Robust Contrast-Adaptive Sharpening)
    if (pc.rcasStrength > 0.01) {
        vec3 nTop = mix(b, c, pp.x);
        vec3 nBot = mix(n, o, pp.x);
        vec3 nLft = mix(e, i, pp.y);
        vec3 nRgt = mix(h, l, pp.y);

        float bLum = lumaFast(nTop);
        float dLum = lumaFast(nLft);
        float eLum = lumaFast(upscaled);
        float fLum = lumaFast(nRgt);
        float hLum = lumaFast(nBot);

        float minL = min(eLum, min(min(bLum, hLum), min(dLum, fLum)));
        float maxL = max(eLum, max(max(bLum, hLum), max(dLum, fLum)));

        // AMD RCAS exact lobe bound preventing clipping at 0.0 and 1.0
        float hitMin = minL / max(4.0 * maxL, 1e-4);
        float hitMax = (1.0 - maxL) / max(4.0 * minL - 4.0, -1.0e4);
        float lobe = max(-hitMin, hitMax);
        float peak = -1.0 / mix(8.0, 4.5, clamp(pc.rcasStrength, 0.0, 1.0));
        float w = clamp(lobe, peak, 0.0);

        // Noise reducer on flat sky/walls so grain isn't amplified
        float nz = clamp((maxL - minL) * 8.0, 0.0, 1.0);
        w *= nz;

        upscaled = clamp((w * (nTop + nBot + nLft + nRgt) + upscaled) / (4.0 * w + 1.0), 0.0, 1.0);
    }

    return upscaled;
}

void main() {
    vec2 uv = clamp(vUV, vec2(0.0), vec2(1.0));
    if (pc.easuEnabled < 0.5) {
        vec3 c = textureLod(uCurrTex, uv, 0.0).rgb;
        if (pc.rcasStrength > 0.01) {
            vec3 n = textureLod(uCurrTex, uv + vec2(0.0, -pc.invInSize.y), 0.0).rgb;
            vec3 s = textureLod(uCurrTex, uv + vec2(0.0,  pc.invInSize.y), 0.0).rgb;
            vec3 w = textureLod(uCurrTex, uv + vec2(-pc.invInSize.x, 0.0), 0.0).rgb;
            vec3 e = textureLod(uCurrTex, uv + vec2( pc.invInSize.x, 0.0), 0.0).rgb;
            float wSharp = -0.14 * clamp(pc.rcasStrength, 0.0, 1.0);
            c = clamp((wSharp * (n + s + w + e) + c) / (4.0 * wSharp + 1.0), 0.0, 1.0);
        }
        outColor = vec4(c, 1.0);
        return;
    }
    outColor = vec4(evalFsr1Easu(uv), 1.0);
}
