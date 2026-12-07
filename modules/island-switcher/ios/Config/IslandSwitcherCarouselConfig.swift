//
//  IslandSwitcherCarouselConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherCarouselConfig: Record {
  @Field var scale: CGFloat = 0.84
  @Field var gap: CGFloat = 14
  @Field var offsetY: CGFloat = 18
  @Field var sideScale: CGFloat = 0.06
  @Field var sideShade: CGFloat = 0.12
  @Field var shadowOpacity: CGFloat = 0.25
}
