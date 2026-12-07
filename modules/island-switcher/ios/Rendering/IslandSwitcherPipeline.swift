//
//  IslandSwitcherPipeline.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

enum IslandSwitcherPipeline: CaseIterable {
  case genie
  case ripple

  var vertexFunction: String {
    switch self {
    case .genie: return "islandSwitcherVertex"
    case .ripple: return "islandSwitcherRippleVertex"
    }
  }

  var fragmentFunction: String {
    switch self {
    case .genie: return "islandSwitcherFragment"
    case .ripple: return "islandSwitcherRippleFragment"
    }
  }
}
