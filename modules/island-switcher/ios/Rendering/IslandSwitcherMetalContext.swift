//
//  IslandSwitcherMetalContext.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal
import UIKit

final class IslandSwitcherMetalContext {
  static let shared: IslandSwitcherMetalContext? = IslandSwitcherMetalContext()

  let device: MTLDevice
  let queue: MTLCommandQueue
  let sampler: MTLSamplerState
  let placeholder: MTLTexture
  private let library: MTLLibrary?
  private var pipelines: [IslandSwitcherPipeline: MTLRenderPipelineState] = [:]

  private init?() {
    guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else { return nil }
    let samplerDescriptor: MTLSamplerDescriptor = MTLSamplerDescriptor()
    samplerDescriptor.minFilter = .linear
    samplerDescriptor.magFilter = .linear
    samplerDescriptor.mipFilter = .linear
    samplerDescriptor.sAddressMode = .clampToEdge
    samplerDescriptor.tAddressMode = .clampToEdge
    let placeholderDescriptor: MTLTextureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm,
      width: 1,
      height: 1,
      mipmapped: false
    )
    guard let sampler = device.makeSamplerState(descriptor: samplerDescriptor),
      let placeholder = device.makeTexture(descriptor: placeholderDescriptor)
    else { return nil }
    self.device = device
    self.queue = queue
    self.sampler = sampler
    self.placeholder = placeholder
    self.library = IslandSwitcherShaderLibrary.load(device: device)
    install()
  }

  func pipeline(_ kind: IslandSwitcherPipeline) -> MTLRenderPipelineState? {
    if let pipeline = pipelines[kind] { return pipeline }
    install()
    return pipelines[kind]
  }

  func makeTexture(size: CGSize, scale: CGFloat, mipmapped: Bool, draw: (CGContext) -> Void) -> MTLTexture? {
    let width: Int = Int((size.width * scale).rounded())
    let height: Int = Int((size.height * scale).rounded())
    guard width > 0, height > 0 else { return nil }
    let bytesPerRow: Int = width * 4
    let bitmapInfo: UInt32 = CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
    guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB),
      let bitmap = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: bytesPerRow,
        space: colorSpace,
        bitmapInfo: bitmapInfo
      )
    else { return nil }
    bitmap.translateBy(x: 0, y: CGFloat(height))
    bitmap.scaleBy(x: CGFloat(width) / size.width, y: -CGFloat(height) / size.height)
    UIGraphicsPushContext(bitmap)
    draw(bitmap)
    UIGraphicsPopContext()
    guard let data = bitmap.data else { return nil }

    let descriptor: MTLTextureDescriptor = MTLTextureDescriptor.texture2DDescriptor(
      pixelFormat: .bgra8Unorm,
      width: width,
      height: height,
      mipmapped: mipmapped
    )
    descriptor.usage = .shaderRead
    guard let texture = device.makeTexture(descriptor: descriptor) else { return nil }
    texture.replace(region: MTLRegionMake2D(0, 0, width, height), mipmapLevel: 0, withBytes: data, bytesPerRow: bytesPerRow)
    if mipmapped, let buffer = queue.makeCommandBuffer(), let blit = buffer.makeBlitCommandEncoder() {
      blit.generateMipmaps(for: texture)
      blit.endEncoding()
      buffer.commit()
    }
    return texture
  }

  private func install() {
    guard let library else { return }
    for kind in IslandSwitcherPipeline.allCases where pipelines[kind] == nil {
      guard let vertex = library.makeFunction(name: kind.vertexFunction),
        let fragment = library.makeFunction(name: kind.fragmentFunction)
      else { continue }
      let descriptor: MTLRenderPipelineDescriptor = MTLRenderPipelineDescriptor()
      descriptor.vertexFunction = vertex
      descriptor.fragmentFunction = fragment
      let attachment: MTLRenderPipelineColorAttachmentDescriptor = descriptor.colorAttachments[0]
      attachment.pixelFormat = .bgra8Unorm
      attachment.isBlendingEnabled = true
      attachment.rgbBlendOperation = .add
      attachment.alphaBlendOperation = .add
      attachment.sourceRGBBlendFactor = .one
      attachment.sourceAlphaBlendFactor = .one
      attachment.destinationRGBBlendFactor = .oneMinusSourceAlpha
      attachment.destinationAlphaBlendFactor = .oneMinusSourceAlpha
      pipelines[kind] = try? device.makeRenderPipelineState(descriptor: descriptor)
    }
  }
}
