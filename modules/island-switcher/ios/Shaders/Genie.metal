//
//  Genie.metal
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#include "Types.h"
#include "Fullscreen.h"
#include "Wave.h"
#include "Shape.h"
#include "Funnel.h"
#include "Aura.h"
#include "Blur.h"

vertex VertexOut islandSwitcherVertex(uint vid [[vertex_id]], constant GenieUniforms &u [[buffer(0)]]) {
  return fullscreenVertex(vid, u.frame.xy);
}

fragment float4 islandSwitcherFragment(
  VertexOut in [[stage_in]],
  constant GenieUniforms &u [[buffer(0)]],
  texture2d<float> content [[texture(0)]],
  sampler linearSampler [[sampler(0)]]
) {
  float2 pixel = in.point;
  float2 p = pixel;
  float rippleLight = 0.0;
  if (u.ripple.w > 0.001) {
    RippleWave wave = rippleWave(pixel, u.ripple, u.wave);
    p = wave.position;
    rippleLight = u.light.x * wave.amount;
  }

  float scale = u.frame.z;
  float top = u.content.x;
  float bottom = u.content.y;

  FunnelRow row = funnelRowAt(p, u);
  float dCard = cardDistance(p, row, u);

  float presence = u.shade.w;
  float2 islandHalf = u.island.zw * presence;
  float dIsland = roundedBox(pixel - u.island.xy, islandHalf, islandHalf.y) + (1.0 - presence) * 2.0;

  Aura aura = islandAura(pixel, dIsland, u);

  float d = smoothUnion(dIsland, dCard, u.effect.x);
  float coverage = saturate(0.5 - d * scale);
  float cardCover = saturate(0.5 - dCard * scale);
  float islandCover = saturate(0.5 - dIsland * scale);

  float height = max(bottom - top, 0.001);
  float v = unstretch(saturate((p.y - top) / height), u.content.z);
  float2 uv = float2((p.x - row.center) / (2.0 * row.halfWidth) + 0.5, v);
  float2 texel = uv * u.texture.xy;
  float2 gx = dfdx(texel);
  float2 gy = dfdy(texel);
  float baseLod = 0.5 * log2(max(max(dot(gx, gx), dot(gy, gy)), 1.0));

  float2 shadowPoint = p - u.shadow.yz;
  float dShadow = cardDistance(shadowPoint, funnelRowAt(shadowPoint, u), u);
  float shadow = u.shade.z * gaussianEdge(dShadow, u.shadow.x);

  float opacity = u.aura.z;
  if (coverage <= 0.0) {
    return float4(aura.glow, saturate(shadow + aura.glowAlpha * 0.4)) * opacity;
  }

  float cardWeight = cardCover * (1.0 - islandCover);
  float3 color = float3(0.0);

  if (cardWeight > 0.0) {
    float proximity = 1.0 - smoothstep(0.0, u.texture.z, dIsland);
    float blur = u.effect.y * proximity * proximity;
    float4 base = sampleBlurred(content, linearSampler, uv, baseLod + blur, blur, u.texture.xy);
    float melt = u.effect.z > 0.01 ? mix(1.0, smoothstep(0.0, u.effect.z, dIsland), u.shade.y) : 1.0;
    float light = (1.0 - u.shade.x) * (1.0 - u.effect.w) * melt * u.frame.w;
    color = base.rgb * light * cardWeight;
    color = max(color + rippleLight * cardWeight, float3(0.0));
  }

  color += aura.rim * coverage * (1.0 - cardWeight);
  float outer = 1.0 - coverage;
  color += aura.glow * outer;
  float alpha = coverage + saturate(shadow + aura.glowAlpha * 0.4) * outer;
  return float4(min(color, float3(alpha)), alpha) * opacity;
}
