//
//  Blur.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

static inline float4 sampleBlurred(texture2d<float> content, sampler linearSampler, float2 uv, float lod, float blur, float2 size) {
  float4 base = content.sample(linearSampler, uv, level(lod));
  if (blur <= 0.05) {
    return base;
  }
  float2 texelStep = exp2(lod) / size;
  float4 blurred = base;
  for (int i = 0; i < 6; i++) {
    float angle = float(i) * 2.39996323 + 0.7;
    float reach = sqrt((float(i) + 0.5) / 6.0) * 1.6;
    blurred += content.sample(linearSampler, uv + float2(cos(angle), sin(angle)) * reach * texelStep, level(lod));
  }
  return mix(base, blurred / 7.0, smoothstep(0.05, 1.0, blur));
}
