//
//  Wave.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

struct RippleWave {
  float2 position;
  float amount;
};

static inline RippleWave rippleWave(float2 position, float4 origin, float4 wave) {
  float2 delta = position - origin.xy;
  float dist = length(delta);
  float time = max(origin.z - dist / max(wave.w, 1.0), 0.0);
  float amount = sin(wave.y * time) * exp(-wave.z * time) * origin.w;
  float2 n = dist > 0.001 ? delta / dist : float2(0.0);
  RippleWave result;
  result.position = position + n * wave.x * amount;
  result.amount = amount;
  return result;
}
