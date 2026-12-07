//
//  IslandSwitcherModule.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore

public class IslandSwitcherModule: Module {
  public func definition() -> ModuleDefinition {
    Name("IslandSwitcher")

    View(IslandSwitcherView.self) {
      Events("onModeChange", "onIndexChange", "onDismiss")

      Prop("mode", "carousel") { (view: IslandSwitcherView, mode: String) in
        view.setMode(IslandSwitcherMode(rawValue: mode) ?? .carousel, animated: view.window != nil, emit: false)
      }

      Prop("dismissEnabled", true) { (view: IslandSwitcherView, enabled: Bool) in
        view.dismissEnabled = enabled
      }

      Prop("hapticsEnabled", true) { (view: IslandSwitcherView, enabled: Bool) in
        view.hapticsEnabled = enabled
      }

      Prop("labels") { (view: IslandSwitcherView, labels: [IslandSwitcherLabel]) in
        view.labels = labels
      }

      Prop("config") { (view: IslandSwitcherView, config: IslandSwitcherConfig) in
        view.config = config
      }

      AsyncFunction("dismiss") { (view: IslandSwitcherView, index: Int) in
        view.dismiss(at: index)
      }.runOnQueue(.main)
    }
  }
}
