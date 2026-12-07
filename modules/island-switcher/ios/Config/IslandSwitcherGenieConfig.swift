//
//  IslandSwitcherGenieConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherGenieConfig: Record {
  @Field var commitProgress: CGFloat = 0.25
  @Field var absorbProgress: CGFloat = 0.97
  @Field var engageEnd: CGFloat = 0.06
  @Field var formEnd: CGFloat = 0.18
  @Field var funnelLength: CGFloat = 0.65
  @Field var funnelFollow: CGFloat = 0.85
  @Field var neckRatio: CGFloat = 0.9
  @Field var topLead: CGFloat = 1
  @Field var bottomLag: CGFloat = 1.6
  @Field var stretch: CGFloat = 0.35
  @Field var baseShrink: CGFloat = 0.8
  @Field var shrinkStart: CGFloat = 0.2
  @Field var contactReach: CGFloat = 120
  @Field var gooMin: CGFloat = 6
  @Field var gooMax: CGFloat = 22
  @Field var gooEnd: CGFloat = 30
  @Field var fillStart: CGFloat = 0.7
  @Field var fillAmount: CGFloat = 1
  @Field var blurMax: CGFloat = 2.2
  @Field var blurReach: CGFloat = 90
  @Field var meltSoftness: CGFloat = 26
  @Field var darkStart: CGFloat = 0.84
  @Field var darkEnd: CGFloat = 0.9
  @Field var swellWidth: CGFloat = 0.1
  @Field var swellHeight: CGFloat = 0.08
  @Field var gulpWidth: CGFloat = 0.14
  @Field var gulpHeight: CGFloat = 0.2
  @Field var sinkScaleLimit: CGFloat = 0.08
}
