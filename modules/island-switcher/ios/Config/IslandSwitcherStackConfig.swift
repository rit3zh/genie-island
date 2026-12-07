//
//  IslandSwitcherStackConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherStackConfig: Record {
  @Field var scale: CGFloat = 0.68
  @Field var offsetY: CGFloat = -10
  @Field var focusShift: CGFloat = 0
  @Field var forwardGap: CGFloat = 12
  @Field var peek: CGFloat = 0.2
  @Field var tail: CGFloat = 0.08
  @Field var depthScale: CGFloat = 0.015
  @Field var depthShade: CGFloat = 0.1
  @Field var shadowOpacity: CGFloat = 0.45
  @Field var visibleDepth: CGFloat = 4
  @Field var dragSpacing: CGFloat = 1
  @Field var labelGap: CGFloat = 22
  @Field var labelInset: CGFloat = 0.115
}
