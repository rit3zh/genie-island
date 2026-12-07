//
//  Aura.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

struct Aura {
  float3 glow;
  float glowAlpha;
  float3 rim;
};

static inline float3 auraPalette(float t) {
  const float3 stops[5] = {
    float3(1.00, 0.62, 0.42),
    float3(1.00, 0.42, 0.66),
    float3(0.72, 0.45, 1.00),
    float3(0.33, 0.58, 1.00),
    float3(0.40, 0.88, 1.00)
  };
  float f = fract(t) * 5.0;
  int i = int(floor(f)) % 5;
  float x = fract(f);
  x = x * x * (3.0 - 2.0 * x);
  return mix(stops[i], stops[(i + 1) % 5], x);
}

static inline Aura islandAura(float2 pixel, float dIsland, constant GenieUniforms &u) {
  Aura aura;
  aura.glow = float3(0.0);
  aura.glowAlpha = 0.0;
  aura.rim = float3(0.0);
  if (u.aura.x <= 0.001) {
    return aura;
  }
  float2 rel = (pixel - u.island.xy) / max(u.island.zw, float2(1.0));
  float angle = atan2(rel.y, rel.x);
  float t = u.aura.y;
  float flow = angle / 6.28318530718 + t * 0.16 + 0.07 * sin(angle * 2.0 - t * 1.6);
  float3 tint = auraPalette(flow);
  float pulse = 0.72 + 0.28 * sin(angle * 3.0 + t * 2.2);
  float reach = max(u.texture.w, 1.0);
  float outside = max(dIsland, 0.0);
  float limit = 1.0 - smoothstep(36.0, 48.0, outside);
  float core = exp(-pow(outside / (reach * 0.45), 2.0));
  float bloom = exp(-outside / reach) * 0.5;
  aura.glowAlpha = saturate(u.aura.x * (core * 0.8 + bloom) * pulse * limit);
  aura.glow = mix(tint, float3(1.0), core * 0.3) * aura.glowAlpha;
  float rim = smoothstep(-2.0, 0.0, dIsland) * (1.0 - smoothstep(0.0, 1.0, dIsland));
  aura.rim = mix(tint, float3(1.0), 0.3) * rim * u.aura.x * (0.55 + 0.45 * pulse);
  return aura;
}
