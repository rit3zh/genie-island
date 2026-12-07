//
//  IslandSwitcherCardFrame.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

struct IslandSwitcherCardFrame {
  var center: CGPoint
  var size: CGSize
  var cornerRadius: CGFloat
  var contentScale: CGFloat
  var shadeTop: CGFloat
  var shadeBottom: CGFloat
  var shadowOpacity: CGFloat
  var alpha: CGFloat
  var zIndex: CGFloat

  func interpolated(to other: IslandSwitcherCardFrame, amount: CGFloat) -> IslandSwitcherCardFrame {
    typealias M = IslandSwitcherMath
    return IslandSwitcherCardFrame(
      center: M.lerp(center, other.center, amount),
      size: M.lerp(size, other.size, amount),
      cornerRadius: M.lerp(cornerRadius, other.cornerRadius, amount),
      contentScale: M.lerp(contentScale, other.contentScale, amount),
      shadeTop: M.lerp(shadeTop, other.shadeTop, amount),
      shadeBottom: M.lerp(shadeBottom, other.shadeBottom, amount),
      shadowOpacity: M.lerp(shadowOpacity, other.shadowOpacity, amount),
      alpha: M.lerp(alpha, other.alpha, amount),
      zIndex: M.lerp(zIndex, other.zIndex, amount)
    )
  }
}
