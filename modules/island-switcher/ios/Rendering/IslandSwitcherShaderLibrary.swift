//
//  IslandSwitcherShaderLibrary.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal

enum IslandSwitcherShaderLibrary {
  static let bundleName: String = "IslandSwitcherShaders"

  static func load(device: MTLDevice) -> MTLLibrary? {
    for root in [Bundle.main, Bundle(for: IslandSwitcherMetalContext.self)] {
      guard
        let url = root.url(forResource: bundleName, withExtension: "bundle"),
        let bundle = Bundle(url: url),
        let library = try? device.makeDefaultLibrary(bundle: bundle)
      else {
        continue
      }
      return library
    }
    NSLog("[IslandSwitcher] \(bundleName) shader library not found")
    return nil
  }
}
