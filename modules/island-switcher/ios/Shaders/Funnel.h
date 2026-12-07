//
//  Funnel.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

struct FunnelRow {
  float center;
  float halfWidth;
  float slope;
};

static inline FunnelRow funnelRow(float y, float side, constant GenieUniforms &u) {
  float span = max(u.funnel.w, 1.0);
  float s = clamp((y - u.funnel.x) / span, 0.0, 1.0);
  float profile = s * s * (3.0 - 2.0 * s);
  float pinch = (1.0 - profile) * u.funnel.z;
  float dPinch = -6.0 * s * (1.0 - s) / span * u.funnel.z;
  FunnelRow row;
  row.halfWidth = max(mix(u.base.z, u.funnel.y, pinch), 0.5);
  row.center = mix(u.base.x, u.island.x, pinch);
  row.slope = (u.island.x - u.base.x) * dPinch + side * (u.funnel.y - u.base.z) * dPinch;
  return row;
}

static inline FunnelRow funnelRowAt(float2 p, constant GenieUniforms &u) {
  float side = p.x >= mix(u.base.x, u.island.x, u.funnel.z * 0.5) ? 1.0 : -1.0;
  FunnelRow row = funnelRow(p.y, side, u);
  side = p.x >= row.center ? 1.0 : -1.0;
  return funnelRow(p.y, side, u);
}

static inline float cardDistance(float2 p, FunnelRow row, constant GenieUniforms &u) {
  float visibleTop = max(u.content.x, u.content.w);
  float bottom = u.content.y;
  float visibleSpan = bottom - visibleTop;
  float dx = (abs(p.x - row.center) - row.halfWidth) * rsqrt(1.0 + row.slope * row.slope);
  float dy = max(visibleTop - p.y, p.y - bottom);
  float radius = max(min(u.base.w, min(row.halfWidth, visibleSpan * 0.5)), 0.0);
  float2 q = float2(dx, dy) + radius;
  return visibleSpan > 0.5 ? length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius : 100000.0;
}

static inline float unstretch(float h, float a) {
  if (a < 0.001) {
    return h;
  }
  float b = 1.0 + a;
  return (b - sqrt(max(b * b - 4.0 * a * h, 0.0))) / (2.0 * a);
}
