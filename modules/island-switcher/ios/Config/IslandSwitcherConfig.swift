//
//  IslandSwitcherConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherConfig: Record {
  @Field var carousel: IslandSwitcherCarouselConfig = IslandSwitcherCarouselConfig()
  @Field var stack: IslandSwitcherStackConfig = IslandSwitcherStackConfig()
  @Field var motion: IslandSwitcherMotionConfig = IslandSwitcherMotionConfig()
  @Field var genie: IslandSwitcherGenieConfig = IslandSwitcherGenieConfig()
  @Field var emerge: IslandSwitcherEmergeConfig = IslandSwitcherEmergeConfig()
}
