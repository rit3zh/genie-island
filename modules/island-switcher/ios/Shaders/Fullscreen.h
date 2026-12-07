//
//  Fullscreen.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

static inline VertexOut fullscreenVertex(uint vid, float2 size) {
  float2 uv = float2(float((vid << 1) & 2), float(vid & 2));
  VertexOut out;
  out.position = float4(uv * float2(2.0, -2.0) + float2(-1.0, 1.0), 0.0, 1.0);
  out.point = uv * size;
  return out;
}
