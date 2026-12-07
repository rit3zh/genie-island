//
//  IslandSwitcherMetalView.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal
import QuartzCore
import UIKit

class IslandSwitcherMetalView: UIView {
  override class var layerClass: AnyClass { CAMetalLayer.self }

  let context: IslandSwitcherMetalContext

  var metalLayer: CAMetalLayer? { layer as? CAMetalLayer }

  var pixelScale: CGFloat {
    metalLayer?.contentsScale ?? UIScreen.main.scale
  }

  init?(frame: CGRect, context: IslandSwitcherMetalContext?) {
    guard let context else { return nil }
    self.context = context
    super.init(frame: frame)
    isUserInteractionEnabled = false
    isOpaque = false
    backgroundColor = .clear
    isHidden = true
    guard let metalLayer else { return nil }
    metalLayer.device = context.device
    metalLayer.pixelFormat = .bgra8Unorm
    metalLayer.isOpaque = false
    metalLayer.framebufferOnly = true
    metalLayer.presentsWithTransaction = true
    metalLayer.colorspace = CGColorSpace(name: CGColorSpace.sRGB)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    let scale: CGFloat = window?.screen.scale ?? UIScreen.main.scale
    contentScaleFactor = scale
    metalLayer?.contentsScale = scale
    metalLayer?.drawableSize = CGSize(width: max(bounds.width * scale, 1), height: max(bounds.height * scale, 1))
  }

  func encode<Uniforms>(
    _ kind: IslandSwitcherPipeline,
    layers: [(uniforms: Uniforms, texture: MTLTexture?)],
    region: CGRect?
  ) {
    guard let metalLayer,
      let pipeline = context.pipeline(kind),
      let drawable = metalLayer.nextDrawable(),
      let buffer = context.queue.makeCommandBuffer()
    else { return }

    let pass: MTLRenderPassDescriptor = MTLRenderPassDescriptor()
    pass.colorAttachments[0].texture = drawable.texture
    pass.colorAttachments[0].loadAction = .clear
    pass.colorAttachments[0].storeAction = .store
    pass.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)

    guard let encoder = buffer.makeRenderCommandEncoder(descriptor: pass) else { return }
    let length: Int = MemoryLayout<Uniforms>.stride
    encoder.setRenderPipelineState(pipeline)
    encoder.setFragmentSamplerState(context.sampler, index: 0)
    let scissor: MTLScissorRect?
    if let region {
      scissor = scissorRect(for: region, drawable: drawable.texture)
    } else {
      scissor = MTLScissorRect(x: 0, y: 0, width: drawable.texture.width, height: drawable.texture.height)
    }
    if let scissor {
      encoder.setScissorRect(scissor)
      for layer in layers {
        var values: Uniforms = layer.uniforms
        encoder.setVertexBytes(&values, length: length, index: 0)
        encoder.setFragmentBytes(&values, length: length, index: 0)
        encoder.setFragmentTexture(layer.texture ?? context.placeholder, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
      }
    }
    encoder.endEncoding()
    buffer.commit()
    buffer.waitUntilScheduled()
    drawable.present()
  }

  private func scissorRect(for region: CGRect, drawable: MTLTexture) -> MTLScissorRect? {
    let scale: CGFloat = pixelScale
    let limit: CGRect = CGRect(x: 0, y: 0, width: drawable.width, height: drawable.height)
    let scaled: CGRect = CGRect(
      x: region.minX * scale,
      y: region.minY * scale,
      width: region.width * scale,
      height: region.height * scale
    ).integral.intersection(limit)
    guard !scaled.isNull, scaled.width >= 1, scaled.height >= 1 else { return nil }
    return MTLScissorRect(x: Int(scaled.minX), y: Int(scaled.minY), width: Int(scaled.width), height: Int(scaled.height))
  }
}
