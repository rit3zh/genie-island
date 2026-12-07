//
//  IslandSwitcherCutout.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

struct IslandSwitcherCutout {
  let kind: IslandSwitcherCutoutKind
  let screenFrame: CGRect
  let displayCornerRadius: CGFloat

  private static let exclusionAreaKey: String = "_exclusionArea"
  private static let displayCornerRadiusKey: String = "_displayCornerRadius"
  private static let fallbackIslandSize: CGSize = CGSize(width: 125.0, height: 37.0)
  private static let fallbackIslandTop: CGFloat = 11.0
  private static let fallbackNotchSize: CGSize = CGSize(width: 210.0, height: 31.0)
  private static let virtualIslandSize: CGSize = CGSize(width: 104.0, height: 30.0)
  private static let virtualIslandTop: CGFloat = 8.0
  private static let fallbackCornerRadius: CGFloat = 44.0
  private static let notchedIslandlessModels: Set<String> = ["iPhone17,5", "iPhone18,5"]

  @MainActor
  static func detect(screen: UIScreen, safeTop: CGFloat) -> IslandSwitcherCutout {
    let width: CGFloat = screen.bounds.width
    let radius: CGFloat = cornerRadius(of: screen)
    if let rect = systemCutoutFrame(of: screen) {
      return IslandSwitcherCutout(kind: rect.minY > 0 ? .island : .notch, screenFrame: rect, displayCornerRadius: radius)
    }
    if isIslandModel() {
      let size: CGSize = fallbackIslandSize
      let frame: CGRect = CGRect(x: (width - size.width) / 2, y: fallbackIslandTop, width: size.width, height: size.height)
      return IslandSwitcherCutout(kind: .island, screenFrame: frame, displayCornerRadius: radius)
    }
    if safeTop > 24 {
      let size: CGSize = fallbackNotchSize
      let frame: CGRect = CGRect(x: (width - size.width) / 2, y: 0, width: size.width, height: size.height)
      return IslandSwitcherCutout(kind: .notch, screenFrame: frame, displayCornerRadius: radius)
    }
    let size: CGSize = virtualIslandSize
    let frame: CGRect = CGRect(x: (width - size.width) / 2, y: virtualIslandTop, width: size.width, height: size.height)
    return IslandSwitcherCutout(kind: .none, screenFrame: frame, displayCornerRadius: radius > 0 ? radius : 0)
  }

  @MainActor
  private static func systemCutoutFrame(of screen: UIScreen) -> CGRect? {
    guard screen.responds(to: NSSelectorFromString(exclusionAreaKey)),
      let area = screen.value(forKey: exclusionAreaKey) as? NSObject,
      area.responds(to: NSSelectorFromString("rect")),
      let rect = area.value(forKey: "rect") as? CGRect,
      !rect.isEmpty
    else {
      return nil
    }
    return rect
  }

  @MainActor
  private static func cornerRadius(of screen: UIScreen) -> CGFloat {
    guard screen.responds(to: NSSelectorFromString(displayCornerRadiusKey)),
      let value = screen.value(forKey: displayCornerRadiusKey) as? CGFloat,
      value > 0
    else {
      return fallbackCornerRadius
    }
    return value
  }

  private static func isIslandModel() -> Bool {
    let identifier: String = modelIdentifier()
    let prefix: String = "iPhone"
    guard identifier.hasPrefix(prefix), !notchedIslandlessModels.contains(identifier) else { return false }
    let model: String = identifier.dropFirst(prefix.count).replacingOccurrences(of: ",", with: ".")
    guard let number = Double(model) else { return false }
    return number > 15.0
  }

  private static func modelIdentifier() -> String {
    #if targetEnvironment(simulator)
      return ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] ?? ""
    #else
      var systemInfo: utsname = utsname()
      uname(&systemInfo)
      let mirror: Mirror = Mirror(reflecting: systemInfo.machine)
      return mirror.children.reduce(into: "") { identifier, element in
        guard let value = element.value as? Int8, value != 0 else { return }
        identifier.append(Character(UnicodeScalar(UInt8(value))))
      }
    #endif
  }
}
