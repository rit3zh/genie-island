//
//  IslandSwitcherLabel.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore
import UIKit

struct IslandSwitcherLabel: Record {
  @Field var title: String = ""
  @Field var symbol: String = ""
  @Field var tint: UIColor = .white
  @Field var colors: [UIColor] = []
}
