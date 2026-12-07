//
//  Types.h
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

#pragma once

#include <metal_stdlib>
using namespace metal;

struct GenieUniforms {
  float4 frame;
  float4 base;
  float4 content;
  float4 funnel;
  float4 island;
  float4 effect;
  float4 shade;
  float4 texture;
  float4 aura;
  float4 ripple;
  float4 wave;
  float4 light;
  float4 shadow;
};

struct RippleUniforms {
  float4 frame;
  float4 origin;
  float4 wave;
  float4 light;
};

struct VertexOut {
  float4 position [[position]];
  float2 point;
};
