//
//  IslandSwitcherLayout.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

enum IslandSwitcherLayout {
  static func carouselSpacing(_ context: IslandSwitcherLayoutContext) -> CGFloat {
    context.size.width * context.carousel.scale + context.carousel.gap
  }

  static func stackForwardSpacing(_ context: IslandSwitcherLayoutContext) -> CGFloat {
    let cardWidth: CGFloat = context.size.width * context.stack.scale
    return (context.size.width + cardWidth) / 2 + context.stack.forwardGap
  }

  static func dragSpacing(_ context: IslandSwitcherLayoutContext, mode: IslandSwitcherMode) -> CGFloat {
    switch mode {
    case .carousel: return max(carouselSpacing(context), 1)
    case .stack: return max(stackForwardSpacing(context) * context.stack.dragSpacing, 1)
    }
  }

  static func carousel(_ offset: CGFloat, slot: CGFloat, context: IslandSwitcherLayoutContext) -> IslandSwitcherCardFrame {
    let config: IslandSwitcherCarouselConfig = context.carousel
    let width: CGFloat = context.size.width
    let height: CGFloat = context.size.height
    let falloff: CGFloat = min(abs(offset), 1)
    let scale: CGFloat = config.scale * (1 - config.sideScale * falloff)
    let distance: CGFloat = abs(offset)
    return IslandSwitcherCardFrame(
      center: CGPoint(x: width / 2 - offset * carouselSpacing(context), y: height / 2 + config.offsetY),
      size: CGSize(width: width * scale, height: height * scale),
      cornerRadius: context.displayCornerRadius * scale,
      contentScale: scale,
      shadeTop: config.sideShade * falloff,
      shadeBottom: config.sideShade * falloff,
      shadowOpacity: config.shadowOpacity,
      alpha: distance > 2.5 ? max(0, 3.5 - distance) : 1,
      zIndex: -slot
    )
  }

  static func stack(_ offset: CGFloat, slot: CGFloat, context: IslandSwitcherLayoutContext) -> IslandSwitcherCardFrame {
    let config: IslandSwitcherStackConfig = context.stack
    let width: CGFloat = context.size.width
    let height: CGFloat = context.size.height
    let cardWidth: CGFloat = width * config.scale
    let depth: CGFloat = max(-offset, 0)
    let shift: CGFloat
    if offset >= 0 {
      shift = offset * stackForwardSpacing(context)
    } else if offset >= -1 {
      shift = offset * cardWidth * config.peek
    } else {
      shift = -cardWidth * config.peek + (offset + 1) * cardWidth * config.tail
    }
    let scale: CGFloat = config.scale * (1 - min(depth, config.visibleDepth) * config.depthScale)
    let shade: CGFloat = min(depth, 3) * config.depthShade
    let alpha: CGFloat = depth > config.visibleDepth ? max(0, 1 - (depth - config.visibleDepth)) : 1
    return IslandSwitcherCardFrame(
      center: CGPoint(x: width / 2 + cardWidth * config.focusShift + shift, y: height / 2 + config.offsetY),
      size: CGSize(width: width * scale, height: height * scale),
      cornerRadius: context.displayCornerRadius * scale,
      contentScale: scale,
      shadeTop: shade,
      shadeBottom: shade,
      shadowOpacity: config.shadowOpacity,
      alpha: alpha,
      zIndex: -slot
    )
  }
}
