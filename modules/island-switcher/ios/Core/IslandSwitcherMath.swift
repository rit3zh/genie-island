//
//  IslandSwitcherMath.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import CoreGraphics

enum IslandSwitcherMath {
  static func clamp(_ value: CGFloat, _ lower: CGFloat, _ upper: CGFloat) -> CGFloat {
    min(max(value, lower), upper)
  }

  static func lerp(_ from: CGFloat, _ to: CGFloat, _ amount: CGFloat) -> CGFloat {
    from + (to - from) * amount
  }

  static func lerp(_ from: CGPoint, _ to: CGPoint, _ amount: CGFloat) -> CGPoint {
    CGPoint(x: lerp(from.x, to.x, amount), y: lerp(from.y, to.y, amount))
  }

  static func lerp(_ from: CGSize, _ to: CGSize, _ amount: CGFloat) -> CGSize {
    CGSize(width: lerp(from.width, to.width, amount), height: lerp(from.height, to.height, amount))
  }

  static func smoothstep(_ edge0: CGFloat, _ edge1: CGFloat, _ value: CGFloat) -> CGFloat {
    let t: CGFloat = clamp((value - edge0) / (edge1 - edge0), 0, 1)
    return t * t * (3 - 2 * t)
  }

  static func ramp(_ start: CGFloat, _ end: CGFloat, _ value: CGFloat) -> CGFloat {
    let lower: CGFloat = min(start, end)
    return smoothstep(lower, max(max(start, end), lower + 0.0001), value)
  }

  static func easeOut(_ value: CGFloat, power: CGFloat) -> CGFloat {
    1 - pow(1 - clamp(value, 0, 1), power)
  }

  static func rubberBand(_ overshoot: CGFloat, dimension: CGFloat) -> CGFloat {
    guard dimension > 0 else { return 0 }
    let sign: CGFloat = overshoot < 0 ? -1 : 1
    let distance: CGFloat = abs(overshoot)
    return sign * (1 - 1 / (distance * 0.55 / dimension + 1)) * dimension
  }

  static func rubberBand(_ value: CGFloat, lower: CGFloat, upper: CGFloat, dimension: CGFloat) -> CGFloat {
    if value < lower { return lower + rubberBand(value - lower, dimension: dimension) }
    if value > upper { return upper + rubberBand(value - upper, dimension: dimension) }
    return value
  }
}
