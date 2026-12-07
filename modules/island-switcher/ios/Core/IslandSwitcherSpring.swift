//
//  IslandSwitcherSpring.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import CoreGraphics

struct IslandSwitcherSpring {
  private(set) var value: CGFloat
  private(set) var velocity: CGFloat = 0
  private(set) var target: CGFloat
  private(set) var isSettled: Bool = true
  private var response: CGFloat
  private var dampingRatio: CGFloat
  private let precision: CGFloat

  init(value: CGFloat, response: CGFloat, dampingRatio: CGFloat, precision: CGFloat) {
    self.value = value
    self.target = value
    self.response = response
    self.dampingRatio = dampingRatio
    self.precision = precision
  }

  var energy: CGFloat {
    let omega: CGFloat = 2 * .pi / response
    let displacement: CGFloat = value - target
    return sqrt(displacement * displacement + pow(velocity / omega, 2))
  }

  mutating func animate(
    to newTarget: CGFloat,
    velocity newVelocity: CGFloat? = nil,
    response newResponse: CGFloat? = nil,
    dampingRatio newDampingRatio: CGFloat? = nil
  ) {
    target = newTarget
    if let newVelocity { velocity = newVelocity }
    if let newResponse { response = newResponse }
    if let newDampingRatio { dampingRatio = newDampingRatio }
    isSettled = false
  }

  mutating func snap(to newValue: CGFloat) {
    value = newValue
    target = newValue
    velocity = 0
    isSettled = true
  }

  mutating func hold(at newValue: CGFloat) {
    snap(to: newValue)
  }

  mutating func impulse(_ amount: CGFloat, response newResponse: CGFloat? = nil, dampingRatio newDampingRatio: CGFloat? = nil) {
    velocity += amount
    if let newResponse { response = newResponse }
    if let newDampingRatio { dampingRatio = newDampingRatio }
    isSettled = false
  }

  mutating func step(_ deltaTime: CGFloat) {
    guard !isSettled else { return }
    let stiffness: CGFloat = pow(2 * .pi / response, 2)
    let damping: CGFloat = 4 * .pi * dampingRatio / response
    let maxStep: CGFloat = 1.0 / 240.0
    var remaining: CGFloat = deltaTime
    while remaining > 0 {
      let step: CGFloat = min(maxStep, remaining)
      let force: CGFloat = -stiffness * (value - target) - damping * velocity
      velocity += force * step
      value += velocity * step
      remaining -= step
    }
    if abs(velocity) < precision * 10 && abs(value - target) < precision {
      value = target
      velocity = 0
      isSettled = true
    }
  }
}
