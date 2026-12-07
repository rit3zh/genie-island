//
//  IslandSwitcherRippleView.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal
import UIKit

final class IslandSwitcherRippleView: IslandSwitcherMetalView {
  private var texture: MTLTexture?

  @discardableResult
  func captureBackdrop(behind view: UIView, scale: CGFloat) -> Bool {
    guard let window = view.window else { return false }
    var layers: [(parent: UIView, below: Int)] = []
    var node: UIView = view
    while let parent = node.superview, node !== window {
      if let index = parent.subviews.firstIndex(of: node) {
        layers.append((parent, index))
      }
      node = parent
    }
    let background: CGColor = Self.backgroundColor(behind: view)
    let size: CGSize = view.bounds.size
    let visible: CGRect = view.bounds
    texture = context.makeTexture(size: size, scale: scale, mipmapped: false) { bitmap in
      bitmap.setFillColor(background)
      bitmap.fill(CGRect(origin: .zero, size: size))
      for (parent, below) in layers.reversed() {
        for sibling in parent.subviews[..<below] where !sibling.isHidden && sibling.alpha > 0.01 {
          let rect: CGRect = sibling.convert(sibling.bounds, to: view)
          guard rect.intersects(visible) else { continue }
          if !sibling.drawHierarchy(in: rect, afterScreenUpdates: false) {
            bitmap.saveGState()
            bitmap.translateBy(x: rect.minX, y: rect.minY)
            sibling.layer.render(in: bitmap)
            bitmap.restoreGState()
          }
        }
      }
    }
    return texture != nil
  }

  func releaseTexture() {
    texture = nil
  }

  var hasBackdrop: Bool { texture != nil }

  func draw(_ uniforms: IslandSwitcherRippleUniforms) {
    encode(.ripple, layers: [(uniforms: uniforms, texture: texture)], region: nil)
  }

  private static func backgroundColor(behind view: UIView) -> CGColor {
    var current: UIView? = view.superview
    while let candidate = current {
      if let color = candidate.backgroundColor?.cgColor, color.alpha > 0.01 { return color }
      if let color = candidate.layer.backgroundColor, color.alpha > 0.01 { return color }
      current = candidate.superview
    }
    return UIColor.black.cgColor
  }
}
