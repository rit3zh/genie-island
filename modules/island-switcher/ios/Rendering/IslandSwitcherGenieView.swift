//
//  IslandSwitcherGenieView.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal
import UIKit

final class IslandSwitcherGenieView: IslandSwitcherMetalView {
  private var texture: MTLTexture?
  private(set) var textureSize: CGSize = .zero

  func capture(_ view: UIView, scale: CGFloat) -> Bool {
    let size: CGSize = view.bounds.size
    guard view.window != nil,
      let texture = context.makeTexture(size: size, scale: scale, mipmapped: true, draw: { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: false)
      })
    else { return false }
    self.texture = texture
    textureSize = CGSize(width: texture.width, height: texture.height)
    return true
  }

  func snapshot(_ view: UIView, scale: CGFloat) -> MTLTexture? {
    let size: CGSize = view.bounds.size
    guard size.width > 0, size.height > 0 else { return nil }
    view.layoutIfNeeded()
    return context.makeTexture(size: size, scale: scale, mipmapped: true) { bitmap in
      view.layer.render(in: bitmap)
    }
  }

  func releaseTexture() {
    texture = nil
    textureSize = .zero
  }

  func draw(_ uniforms: IslandSwitcherGenieUniforms, region: CGRect) {
    encode(.genie, layers: [(uniforms: uniforms, texture: texture)], region: region)
  }

  func draw(scene: [IslandSwitcherGenieLayer]) {
    encode(.genie, layers: scene.map { (uniforms: $0.uniforms, texture: $0.texture) }, region: nil)
  }
}
