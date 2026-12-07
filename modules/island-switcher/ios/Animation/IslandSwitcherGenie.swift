//
//  IslandSwitcherGenie.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

enum IslandSwitcherGenie {
  static let regionPadding: CGFloat = IslandSwitcherCard.shadowOffsetY + IslandSwitcherCard.shadowRadius * 3

  static func travel(from frame: IslandSwitcherCardFrame, island: CGRect) -> CGFloat {
    max(frame.center.y - island.midY, 140)
  }

  static func progress(lift: CGFloat, travel: CGFloat) -> CGFloat {
    IslandSwitcherMath.clamp(-lift / travel, 0, 1)
  }

  static func state(
    config c: IslandSwitcherGenieConfig,
    base: IslandSwitcherCardFrame?,
    lift: CGFloat,
    drift: CGFloat,
    travel: CGFloat,
    island: CGRect,
    gulp: CGFloat,
    presence: CGFloat,
    pose: IslandSwitcherIslandPose = .rest,
    formEnd: CGFloat? = nil,
    viewSize: CGSize,
    pixelScale: CGFloat,
    textureSize: CGSize
  ) -> IslandSwitcherGenieState {
    typealias M = IslandSwitcherMath
    let progress: CGFloat = base == nil ? 1 : self.progress(lift: lift, travel: travel)
    let engage: CGFloat = M.ramp(0, c.engageEnd, progress)

    var contact: CGFloat = 0
    var top: CGFloat = -10_000
    if let base {
      let sink: CGFloat = max(lift, 0)
      let sinkScale: CGFloat = 1 - min(sink / 1500, c.sinkScaleLimit)
      let restTop: CGFloat = base.center.y + sink * 0.5 - base.size.height * sinkScale / 2
      top = restTop - c.topLead * progress * travel
      contact = (1 - M.ramp(0, c.contactReach, top - island.maxY)) * engage
      if let formEnd { contact *= M.ramp(0, formEnd, progress) }
    }

    let ending: CGFloat = base == nil ? 0 : M.clamp(progress / max(c.absorbProgress, 0.01), 0, 1)
    let swallow: CGFloat = M.smoothstep(min(c.fillStart, 0.99), 1, ending)
    let fill: CGFloat = c.fillAmount * swallow
    let swell: CGFloat = contact * (1 - swallow)
    let reach: CGFloat = abs(pose.sway)
    let fullness: CGFloat = gulp + fill + pose.fill
    let islandHalfWidth: CGFloat = island.width / 2 * (1 + c.swellWidth * swell + c.gulpWidth * fullness) + reach / 2
    let islandHalfHeight: CGFloat = island.height / 2 * (1 + c.swellHeight * swell + c.gulpHeight * fullness) + reach * 0.08
    let islandCenter: CGPoint = CGPoint(x: island.midX + pose.sway / 2, y: island.minY + islandHalfHeight - gulp)

    var uniforms: IslandSwitcherGenieUniforms = IslandSwitcherGenieUniforms()
    uniforms.island = SIMD4<Float>(Float(islandCenter.x), Float(islandCenter.y), Float(islandHalfWidth), Float(islandHalfHeight))
    uniforms.texture = SIMD4<Float>(
      Float(max(textureSize.width, 1)),
      Float(max(textureSize.height, 1)),
      Float(c.blurReach),
      Float(pose.glowReach)
    )
    uniforms.aura = SIMD4<Float>(Float(pose.glow), Float(pose.time), 1, 0)

    let islandRegion: CGRect = CGRect(
      x: islandCenter.x - islandHalfWidth,
      y: islandCenter.y - islandHalfHeight,
      width: islandHalfWidth * 2,
      height: islandHalfHeight * 2
    ).insetBy(dx: -regionPadding, dy: -regionPadding)

    guard let base else {
      uniforms.frame = SIMD4<Float>(Float(viewSize.width), Float(viewSize.height), Float(pixelScale), 0)
      uniforms.base = SIMD4<Float>(Float(islandCenter.x), 0, 0, 0)
      uniforms.content = SIMD4<Float>(-10_000, -10_000, 0, -10_000)
      uniforms.funnel = SIMD4<Float>(Float(islandCenter.y), Float(islandHalfWidth), 0, 1)
      uniforms.effect = SIMD4<Float>(0, 0, 1, 0)
      uniforms.shade = SIMD4<Float>(0, 0, 0, Float(presence))
      let empty: IslandSwitcherCardFrame = IslandSwitcherCardFrame(
        center: islandCenter, size: .zero, cornerRadius: 0, contentScale: 0, shadeTop: 1, shadeBottom: 1,
        shadowOpacity: 0, alpha: 0, zIndex: 0
      )
      return IslandSwitcherGenieState(uniforms: uniforms, progress: 1, fill: 0, region: islandRegion, fallback: empty)
    }

    let sink: CGFloat = max(lift, 0)
    let sinkScale: CGFloat = 1 - min(sink / 1500, c.sinkScaleLimit)
    let restHeight: CGFloat = base.size.height * sinkScale
    let restBottom: CGFloat = base.center.y + sink * 0.5 + restHeight / 2
    let wideCenterX: CGFloat = base.center.x + drift

    let form: CGFloat = M.ramp(0, formEnd ?? c.formEnd, progress)
    let mouthY: CGFloat = islandCenter.y
    let clipY: CGFloat = islandCenter.y + islandHalfHeight * M.lerp(1, 0.4, form)
    let neckHalf: CGFloat = islandHalfWidth * c.neckRatio
    let shrink: CGFloat = M.clamp(c.baseShrink, 0, 1)
    let narrowing: CGFloat = shrink * M.smoothstep(min(c.shrinkStart, 0.99), 1, ending) + (1 - shrink) * swallow
    let wideHalf: CGFloat = M.lerp(base.size.width * sinkScale / 2, neckHalf, narrowing)
    let rounding: CGFloat = M.smoothstep(max(c.fillStart - 0.15, 0), 1, ending)
    let radius: CGFloat = M.lerp(base.cornerRadius * sinkScale, max(neckHalf, wideHalf), rounding)
    let bottom: CGFloat = max(M.lerp(restBottom, mouthY, pow(ending, max(c.bottomLag, 0.1))), top + 1)
    let funnelBase: CGFloat = M.lerp(restBottom, bottom, M.clamp(c.funnelFollow, 0, 1))
    let curveLength: CGFloat = max((funnelBase - mouthY) * M.clamp(c.funnelLength, 0.1, 1), 1)
    let stretch: CGFloat = M.clamp(c.stretch, 0, 0.9) * form

    let contactGoo: CGFloat = M.lerp(c.gooMin, c.gooMax, contact) * engage
    let dropGoo: CGFloat = c.gooEnd * M.smoothstep(max(c.fillStart - 0.2, 0), c.fillStart + 0.1, ending)
    let goo: CGFloat = (contactGoo + dropGoo) * (1 - M.smoothstep(0.96, 1, ending))
    let darkness: CGFloat = M.ramp(c.darkStart, c.darkEnd, progress)
    let shadow: CGFloat = base.shadowOpacity * base.alpha * (1 - M.smoothstep(0, 0.35, progress))

    uniforms.frame = SIMD4<Float>(Float(viewSize.width), Float(viewSize.height), Float(pixelScale), Float(base.alpha))
    uniforms.base = SIMD4<Float>(Float(wideCenterX), Float(funnelBase), Float(wideHalf), Float(radius))
    uniforms.content = SIMD4<Float>(Float(top), Float(bottom), Float(stretch), Float(clipY))
    uniforms.funnel = SIMD4<Float>(Float(mouthY), Float(neckHalf), Float(form), Float(curveLength))
    uniforms.effect = SIMD4<Float>(Float(goo), Float(c.blurMax * contact), Float(c.meltSoftness), Float(darkness))
    uniforms.shade = SIMD4<Float>(Float(base.shadeTop), Float(contact), Float(shadow), Float(presence))

    let left: CGFloat = min(wideCenterX - wideHalf, islandCenter.x - islandHalfWidth)
    let right: CGFloat = max(wideCenterX + wideHalf, islandCenter.x + islandHalfWidth)
    let regionTop: CGFloat = min(max(top, clipY) - radius, islandCenter.y - islandHalfHeight)
    let cardRegion: CGRect = CGRect(
      x: left,
      y: regionTop,
      width: right - left,
      height: max(bottom - regionTop, 1)
    ).insetBy(dx: -regionPadding, dy: -regionPadding)

    let visibleTop: CGFloat = max(top, clipY)
    let midY: CGFloat = (visibleTop + bottom) / 2
    let s: CGFloat = M.clamp((midY - mouthY) / curveLength, 0, 1)
    let pinch: CGFloat = (1 - s * s * (3 - 2 * s)) * form
    let midHalf: CGFloat = M.lerp(wideHalf, neckHalf, pinch)
    let fallback: IslandSwitcherCardFrame = IslandSwitcherCardFrame(
      center: CGPoint(x: M.lerp(wideCenterX, islandCenter.x, pinch), y: midY),
      size: CGSize(width: midHalf * 2, height: max(bottom - visibleTop, 0)),
      cornerRadius: min(radius, midHalf),
      contentScale: base.contentScale * midHalf * 2 / max(base.size.width, 1),
      shadeTop: max(base.shadeTop, darkness),
      shadeBottom: max(base.shadeBottom, darkness),
      shadowOpacity: shadow,
      alpha: base.alpha * (1 - M.smoothstep(0.85, 1, progress)),
      zIndex: 10_000
    )

    return IslandSwitcherGenieState(
      uniforms: uniforms,
      progress: progress,
      fill: fill,
      region: cardRegion.union(islandRegion),
      fallback: fallback
    )
  }
}
