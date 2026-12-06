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
    float rcasStrength;
    float easuEnabled;
    float motionScale;   // typically 1.0 (0.5 midpoint bidirectional warp)
    float pad0;
} pc;

float lumaFast(vec3 c) {
    return c.g * 0.587 + c.r * 0.299 + c.b * 0.114;
}

// Symmetric patch cost |Prev(uv - 0.5*v) - Curr(uv + 0.5*v)| across 3-tap cross
float evalMotionCost(vec2 uv, vec2 flowUV, vec2 tx) {
    vec2 pUV = clamp(uv - 0.5 * flowUV, vec2(0.0), vec2(1.0));
    vec2 cUV = clamp(uv + 0.5 * flowUV, vec2(0.0), vec2(1.0));

    vec3 p0 = textureLod(uPrevTex, pUV, 0.0).rgb;
    vec3 c0 = textureLod(uCurrTex, cUV, 0.0).rgb;
    float diff0 = dot(abs(p0 - c0), vec3(0.35, 0.50, 0.15));

    float pX = lumaFast(textureLod(uPrevTex, clamp(pUV + vec2(tx.x * 1.5, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb);
    float cX = lumaFast(textureLod(uCurrTex, clamp(cUV + vec2(tx.x * 1.5, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb);
    float pY = lumaFast(textureLod(uPrevTex, clamp(pUV + vec2(0.0, tx.y * 1.5), vec2(0.0), vec2(1.0)), 0.0).rgb);
    float cY = lumaFast(textureLod(uCurrTex, clamp(cUV + vec2(0.0, tx.y * 1.5), vec2(0.0), vec2(1.0)), 0.0).rgb);

    // Slight zero-motion prior prevents random drift on flat asphalt/sky
    float reg = length(flowUV * pc.inSize) * 0.0018;
    return diff0 * 0.60 + (abs(pX - cX) + abs(pY - cY)) * 0.20 + reg;
}

// Fast 5-tap edge-directed Catmull-Rom / RCAS sample for crisp warped frames
vec3 sampleSharp(sampler2D tex, vec2 uv, vec2 tx, float sharp) {
    vec2 clampedUV = clamp(uv, vec2(0.0), vec2(1.0));
    vec3 c = textureLod(tex, clampedUV, 0.0).rgb;
    if (sharp <= 0.01) {
        return c;
    }
    vec3 n = textureLod(tex, clamp(clampedUV + vec2(0.0, -tx.y * 0.85), vec2(0.0), vec2(1.0)), 0.0).rgb;
    vec3 s = textureLod(tex, clamp(clampedUV + vec2(0.0,  tx.y * 0.85), vec2(0.0), vec2(1.0)), 0.0).rgb;
    vec3 w = textureLod(tex, clamp(clampedUV + vec2(-tx.x * 0.85, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb;
    vec3 e = textureLod(tex, clamp(clampedUV + vec2( tx.x * 0.85, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb;

    float cL = lumaFast(c);
    float minL = min(cL, min(min(lumaFast(n), lumaFast(s)), min(lumaFast(w), lumaFast(e))));
    float maxL = max(cL, max(max(lumaFast(n), lumaFast(s)), max(lumaFast(w), lumaFast(e))));

    float hitMin = minL / max(4.0 * maxL, 1e-4);
    float hitMax = (1.0 - maxL) / max(4.0 * minL - 4.0, -1.0e4);
    float lobe = max(-hitMin, hitMax);
    float peak = -1.0 / mix(8.0, 4.6, clamp(sharp, 0.0, 1.0));
    float wt = clamp(lobe, peak, 0.0) * clamp((maxL - minL) * 8.0, 0.0, 1.0);

    vec3 minRGB = min(c, min(min(n, s), min(w, e)));
    vec3 maxRGB = max(c, max(max(n, s), max(w, e)));
    vec3 res = (wt * (n + s + w + e) + c) / (4.0 * wt + 1.0);
    return clamp(res, minRGB, maxRGB);
}

void main() {
    vec2 uv = clamp(vUV, vec2(0.0), vec2(1.0));
    vec2 tx = pc.invInSize;

    vec3 curr0 = textureLod(uCurrTex, uv, 0.0).rgb;
    vec3 prev0 = textureLod(uPrevTex, uv, 0.0).rgb;

    // 1. Static pixel / HUD / Minimap / Crosshair fast-exit guard:
    // Stationary UI elements have near-zero frame-to-frame delta -> preserve razor-sharp UI!
    float staticDelta = dot(abs(curr0 - prev0), vec3(0.35, 0.50, 0.15));
    if (staticDelta < 0.006) {
        outColor = vec4(sampleSharp(uCurrTex, uv, tx, pc.rcasStrength), 1.0);
        return;
    }

    // 2. Hierarchical Cross-Diamond Motion Search (fine + medium + fast camera pan):
    vec2 bestFlow = vec2(0.0);
    float bestCost = evalMotionCost(uv, vec2(0.0), tx);

    // Coarse horizontal + vertical + diagonal candidates (handles driving & camera rotation)
    const vec2 kCandidates[12] = vec2[12](
        vec2(-2.0,  0.0), vec2( 2.0,  0.0), vec2( 0.0, -2.0), vec2( 0.0,  2.0),
        vec2(-5.0,  0.0), vec2( 5.0,  0.0), vec2( 0.0, -4.5), vec2( 0.0,  4.5),
        vec2(-3.5, -2.5), vec2( 3.5, -2.5), vec2(-3.5,  2.5), vec2( 3.5,  2.5)
    );
    for (int i = 0; i < 12; ++i) {
        vec2 candUV = kCandidates[i] * tx;
        float cost = evalMotionCost(uv, candUV, tx);
        if (cost < bestCost) {
            bestCost = cost;
            bestFlow = candUV;
        }
    }

    // Wide horizontal pan check for fast GTA V vehicle camera turns
    vec2 wideL = vec2(-9.5 * tx.x, bestFlow.y);
    float costWL = evalMotionCost(uv, wideL, tx);
    if (costWL < bestCost) { bestCost = costWL; bestFlow = wideL; }

    vec2 wideR = vec2( 9.5 * tx.x, bestFlow.y);
    float costWR = evalMotionCost(uv, wideR, tx);
    if (costWR < bestCost) { bestCost = costWR; bestFlow = wideR; }

    // 3. 1-step Sub-pixel Optical Flow (Lucas-Kanade gradient step around bestFlow)
    vec2 pCenter = clamp(uv - 0.5 * bestFlow, vec2(0.0), vec2(1.0));
    vec2 cCenter = clamp(uv + 0.5 * bestFlow, vec2(0.0), vec2(1.0));
    float lP = lumaFast(textureLod(uPrevTex, pCenter, 0.0).rgb);
    float lC = lumaFast(textureLod(uCurrTex, cCenter, 0.0).rgb);
    float gx = 0.5 * (
        lumaFast(textureLod(uCurrTex, clamp(cCenter + vec2(tx.x, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb) -
        lumaFast(textureLod(uCurrTex, clamp(cCenter - vec2(tx.x, 0.0), vec2(0.0), vec2(1.0)), 0.0).rgb)
    );
    float gy = 0.5 * (
        lumaFast(textureLod(uCurrTex, clamp(cCenter + vec2(0.0, tx.y), vec2(0.0), vec2(1.0)), 0.0).rgb) -
        lumaFast(textureLod(uCurrTex, clamp(cCenter - vec2(0.0, tx.y), vec2(0.0), vec2(1.0)), 0.0).rgb)
    );
    float it = lC - lP;
    float denom = gx * gx + gy * gy + 0.02;
    vec2 subTexel = clamp(-it * vec2(gx, gy) / denom, vec2(-1.25), vec2(1.25)) * tx;
    bestFlow = (bestFlow + subTexel) * pc.motionScale;

    // 4. Bidirectional Motion-Compensated Midpoint Warp + Occlusion / Scene-Cut Fallback
    vec3 warpPrev = sampleSharp(uPrevTex, uv - 0.5 * bestFlow, tx, pc.rcasStrength);
    vec3 warpCurr = sampleSharp(uCurrTex, uv + 0.5 * bestFlow, tx, pc.rcasStrength);

    float photoErr = dot(abs(warpPrev - warpCurr), vec3(0.35, 0.50, 0.15));
    // High consistency (photoErr < 0.06) -> true 50/50 motion-compensated frame
    // Disocclusion or scene cut (photoErr > 0.24) -> cleanly collapse to unwarped current frame (zero ghosting!)
    float confidence = 1.0 - smoothstep(0.06, 0.24, photoErr);
    vec3 midComp = mix(warpCurr, 0.5 * (warpPrev + warpCurr), 0.85);
    vec3 sharpCurr = sampleSharp(uCurrTex, uv, tx, pc.rcasStrength);
    vec3 result = mix(sharpCurr, midComp, confidence);

    outColor = vec4(clamp(result, 0.0, 1.0), 1.0);
}
