//
//  IslandSwitcherMotionConfig.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

struct IslandSwitcherMotionConfig: Record {
  @Field var scrollFollowResponse: CGFloat = 0.07
  @Field var scrollResponse: CGFloat = 0.4
  @Field var scrollDamping: CGFloat = 0.92
  @Field var carouselProjection: CGFloat = 0.14
  @Field var stackProjection: CGFloat = 0.3
  @Field var edgeResistance: CGFloat = 0.6
  @Field var modeResponse: CGFloat = 0.46
  @Field var modeStagger: CGFloat = 0.025
  @Field var modeDamping: CGFloat = 0.9
  @Field var slotResponse: CGFloat = 0.5
  @Field var slotDamping: CGFloat = 0.88
  @Field var appearResponse: CGFloat = 0.55
  @Field var appearStagger: CGFloat = 0.05
  @Field var appearDamping: CGFloat = 0.8
  @Field var appearScale: CGFloat = 0.9
  @Field var appearOffset: CGFloat = 46
  @Field var commitResponse: CGFloat = 0.5
  @Field var commitDamping: CGFloat = 1
  @Field var commitOvershoot: CGFloat = 1.1
  @Field var programmaticResponse: CGFloat = 0.6
  @Field var cancelResponse: CGFloat = 0.5
  @Field var cancelDamping: CGFloat = 0.8
  @Field var flingVelocity: CGFloat = 700
  @Field var driftFollow: CGFloat = 0.5
  @Field var sinkLimit: CGFloat = 200
  @Field var gulpImpulse: CGFloat = 3.5
  @Field var gulpResponse: CGFloat = 0.46
  @Field var gulpDamping: CGFloat = 0.58
  @Field var dragResponse: CGFloat = 0.12
  @Field var commitVelocityLimit: CGFloat = 2000
  @Field var maxTextureScale: CGFloat = 2.4
}
