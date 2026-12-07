//
//  IslandSwitcherGenieUniforms.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

struct IslandSwitcherGenieUniforms {
  var frame: SIMD4<Float> = .zero
  var base: SIMD4<Float> = .zero
  var content: SIMD4<Float> = .zero
  var funnel: SIMD4<Float> = .zero
  var island: SIMD4<Float> = .zero
  var effect: SIMD4<Float> = .zero
  var shade: SIMD4<Float> = .zero
  var texture: SIMD4<Float> = .zero
  var aura: SIMD4<Float> = SIMD4<Float>(0, 0, 1, 0)
  var ripple: SIMD4<Float> = .zero
  var wave: SIMD4<Float> = .zero
  var light: SIMD4<Float> = .zero
  var shadow: SIMD4<Float> = SIMD4<Float>(
    Float(IslandSwitcherCard.shadowRadius), 0, Float(IslandSwitcherCard.shadowOffsetY), 0
  )
}
