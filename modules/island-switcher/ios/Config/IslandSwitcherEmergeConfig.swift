//
//  IslandSwitcherEmergeConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherEmergeConfig: Record {
  @Field var enabled: Bool = true
  @Field var wobbleDuration: CGFloat = 0.6
  @Field var wobbleCycles: CGFloat = 2.5
  @Field var wobbleAmplitude: CGFloat = 9
  @Field var emitResponse: CGFloat = 0.7
  @Field var emitDamping: CGFloat = 1
  @Field var emitThrow: CGFloat = 0.2
  @Field var pourRelease: CGFloat = 0.5
  @Field var rippleStart: CGFloat = 0.12
  @Field var deckStart: CGFloat = 0.06
  @Field var deckStagger: CGFloat = 0.05
  @Field var deckResponse: CGFloat = 0.62
  @Field var deckDamping: CGFloat = 1
  @Field var deckScale: CGFloat = 0.94
  @Field var glowIntensity: CGFloat = 1
  @Field var glowReach: CGFloat = 14
  @Field var glowFade: CGFloat = 1.6
  @Field var rippleAmplitude: CGFloat = 14
  @Field var rippleFrequency: CGFloat = 15
  @Field var rippleDecay: CGFloat = 8
  @Field var rippleSpeed: CGFloat = 1200
  @Field var rippleLight: CGFloat = 0.3
  @Field var cardRipple: CGFloat = 1
}
