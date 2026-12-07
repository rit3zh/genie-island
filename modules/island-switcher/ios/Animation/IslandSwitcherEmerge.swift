//
//  IslandSwitcherEmerge.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

enum IslandSwitcherEmerge {
  typealias M = IslandSwitcherMath

  static func windUp(_ clock: CGFloat, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    M.clamp(clock / max(c.wobbleDuration, 0.01), 0, 1)
  }

  static func sway(windUp u: CGFloat, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    let envelope: CGFloat = M.smoothstep(0, 0.2, u) * (1 - M.smoothstep(0.78, 1, u)) * (0.4 + 0.6 * u)
    return c.wobbleAmplitude * envelope * sin(2 * .pi * c.wobbleCycles * u)
  }

  static func swayPeak(windUp u: CGFloat, config c: IslandSwitcherEmergeConfig) -> Int {
    Int((u * c.wobbleCycles * 2 + 0.5).rounded(.down))
  }

  static func glow(clock: CGFloat, emittedAt: CGFloat?, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    guard let emittedAt else {
      return c.glowIntensity * M.smoothstep(0, 0.8, windUp(clock, config: c))
    }
    return c.glowIntensity * exp(-max(clock - emittedAt, 0) * c.glowFade)
  }

  static func rippleDuration(size: CGSize, origin: CGPoint, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    rippleReach(size: size, origin: origin) / max(c.rippleSpeed, 1) + log(30) / max(c.rippleDecay, 0.1)
  }

  static func rippleReach(size: CGSize, origin: CGPoint) -> CGFloat {
    let dx: CGFloat = max(origin.x, size.width - origin.x)
    let dy: CGFloat = max(origin.y, size.height - origin.y)
    return sqrt(dx * dx + dy * dy)
  }

  static func rippleStrength(time: CGFloat, size: CGSize, origin: CGPoint, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    let duration: CGFloat = rippleDuration(size: size, origin: origin, config: c)
    return 1 - M.smoothstep(duration * 0.8, duration, time)
  }

  static func rippleWave(distance: CGFloat, time: CGFloat, strength: CGFloat, config c: IslandSwitcherEmergeConfig) -> CGFloat {
    let local: CGFloat = max(time - distance / max(c.rippleSpeed, 1), 0)
    return sin(c.rippleFrequency * local) * exp(-c.rippleDecay * local) * strength
  }

  static func rippleOffset(
    at point: CGPoint,
    origin: CGPoint,
    time: CGFloat,
    size: CGSize,
    config c: IslandSwitcherEmergeConfig
  ) -> CGPoint {
    let dx: CGFloat = point.x - origin.x
    let dy: CGFloat = point.y - origin.y
    let distance: CGFloat = sqrt(dx * dx + dy * dy)
    guard distance > 0.001 else { return .zero }
    let strength: CGFloat = rippleStrength(time: time, size: size, origin: origin, config: c)
    let push: CGFloat = -c.rippleAmplitude * c.cardRipple * rippleWave(distance: distance, time: time, strength: strength, config: c)
    return CGPoint(x: dx / distance * push, y: dy / distance * push)
  }

  static func rippleUniforms(
    time: CGFloat,
    origin: CGPoint,
    size: CGSize,
    pixelScale: CGFloat,
    config c: IslandSwitcherEmergeConfig
  ) -> IslandSwitcherRippleUniforms {
    let strength: CGFloat = rippleStrength(time: time, size: size, origin: origin, config: c)
    var uniforms: IslandSwitcherRippleUniforms = IslandSwitcherRippleUniforms()
    uniforms.frame = SIMD4<Float>(Float(size.width), Float(size.height), Float(pixelScale), 0)
    uniforms.origin = SIMD4<Float>(Float(origin.x), Float(origin.y), Float(time), Float(strength))
    uniforms.wave = SIMD4<Float>(Float(c.rippleAmplitude), Float(c.rippleFrequency), Float(c.rippleDecay), Float(c.rippleSpeed))
    uniforms.light = SIMD4<Float>(Float(c.rippleLight), 0, 0, 0)
    return uniforms
  }

  static func applyRipple(
    to uniforms: inout IslandSwitcherGenieUniforms,
    time: CGFloat,
    origin: CGPoint,
    size: CGSize,
    config c: IslandSwitcherEmergeConfig
  ) {
    let strength: CGFloat = rippleStrength(time: time, size: size, origin: origin, config: c) * c.cardRipple
    uniforms.ripple = SIMD4<Float>(Float(origin.x), Float(origin.y), Float(time), Float(strength))
    uniforms.wave = SIMD4<Float>(Float(c.rippleAmplitude), Float(c.rippleFrequency), Float(c.rippleDecay), Float(c.rippleSpeed))
    uniforms.light = SIMD4<Float>(Float(c.rippleLight), 0, 0, 0)
  }

  static func cardUniforms(
    _ frame: IslandSwitcherCardFrame,
    viewSize: CGSize,
    pixelScale: CGFloat,
    textureSize: CGSize
  ) -> IslandSwitcherGenieUniforms {
    let halfWidth: CGFloat = frame.size.width / 2
    let top: CGFloat = frame.center.y - frame.size.height / 2
    let bottom: CGFloat = frame.center.y + frame.size.height / 2
    var uniforms: IslandSwitcherGenieUniforms = IslandSwitcherGenieUniforms()
    uniforms.frame = SIMD4<Float>(Float(viewSize.width), Float(viewSize.height), Float(pixelScale), 1)
    uniforms.base = SIMD4<Float>(Float(frame.center.x), Float(bottom), Float(halfWidth), Float(frame.cornerRadius))
    uniforms.content = SIMD4<Float>(Float(top), Float(bottom), 0, -10_000)
    uniforms.funnel = SIMD4<Float>(Float(top), Float(halfWidth), 0, Float(max(frame.size.height, 1)))
    uniforms.island = SIMD4<Float>(-10_000, -10_000, 0, 0)
    uniforms.effect = .zero
    uniforms.shade = SIMD4<Float>(Float(max(frame.shadeTop, frame.shadeBottom)), 0, Float(frame.shadowOpacity), 0)
    uniforms.texture = SIMD4<Float>(Float(max(textureSize.width, 1)), Float(max(textureSize.height, 1)), 1, 0)
    uniforms.aura = SIMD4<Float>(0, 0, Float(M.clamp(frame.alpha, 0, 1)), 0)
    return uniforms
  }
}
