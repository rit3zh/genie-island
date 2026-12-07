//
//  Ripple.metal
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#include "Types.h"
#include "Fullscreen.h"
#include "Wave.h"

vertex VertexOut islandSwitcherRippleVertex(uint vid [[vertex_id]], constant RippleUniforms &u [[buffer(0)]]) {
  return fullscreenVertex(vid, u.frame.xy);
}

fragment float4 islandSwitcherRippleFragment(
  VertexOut in [[stage_in]],
  constant RippleUniforms &u [[buffer(0)]],
  texture2d<float> backdrop [[texture(0)]],
  sampler linearSampler [[sampler(0)]]
) {
  float2 size = max(u.frame.xy, float2(1.0));
  RippleWave wave = rippleWave(in.point, u.origin, u.wave);
  float3 color = backdrop.sample(linearSampler, wave.position / size).rgb;
  color += u.light.x * wave.amount;
  return float4(saturate(color), 1.0);
}
