//
//  Shape.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include "Types.h"

static inline float roundedBox(float2 p, float2 halfSize, float radius) {
  float2 q = abs(p) - halfSize + radius;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

static inline float gaussianEdge(float d, float sigma) {
  return 1.0 / (1.0 + exp(min(1.702 * d / max(sigma, 0.001), 80.0)));
}

static inline float smoothUnion(float a, float b, float k) {
  if (k <= 0.0001) {
    return min(a, b);
  }
  float h = max(k - abs(a - b), 0.0) / k;
  return min(a, b) - h * h * h * k * (1.0 / 6.0);
}
