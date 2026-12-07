//
//  IslandSwitcherCard.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import Metal
import UIKit

final class IslandSwitcherCard: UIView {
  static let shadowRadius: CGFloat = 28
  static let shadowOffsetY: CGFloat = 16

  let content: UIView
  let header: IslandSwitcherCardHeader = IslandSwitcherCardHeader()
  var slot: IslandSwitcherSpring
  var blend: IslandSwitcherSpring
  var appear: IslandSwitcherSpring
  var lift: IslandSwitcherSpring = IslandSwitcherSpring(value: 0, response: 0.45, dampingRatio: 0.8, precision: 0.1)
  var drift: IslandSwitcherSpring = IslandSwitcherSpring(value: 0, response: 0.45, dampingRatio: 0.85, precision: 0.1)
  var emergeDelay: CGFloat?
  var isDealt: Bool = false
  var texture: MTLTexture?
  var textureFailed: Bool = false
  var presentedAlpha: CGFloat = 1
  var phase: IslandSwitcherCardPhase = .idle
  var frozenFrame: IslandSwitcherCardFrame?
  var travel: CGFloat = 1
  var dragOrigin: CGFloat = 0

  private let clipView: UIView = UIView()
  private let contentContainer: UIView = UIView()
  private let shadeView: UIView = UIView()

  var isAlive: Bool { phase != .absorbed }

  var isMorphing: Bool {
    switch phase {
    case .dragging, .settling, .committing, .emerging: return true
    case .idle, .absorbed: return false
    }
  }

  var isAtRest: Bool {
    slot.isSettled && blend.isSettled && appear.isSettled && lift.isSettled && drift.isSettled
  }

  init(content: UIView, slot: CGFloat, blend: CGFloat, appear: CGFloat) {
    self.content = content
    self.slot = IslandSwitcherSpring(value: slot, response: 0.5, dampingRatio: 0.86, precision: 0.0005)
    self.blend = IslandSwitcherSpring(value: blend, response: 0.5, dampingRatio: 0.86, precision: 0.0005)
    self.appear = IslandSwitcherSpring(value: appear, response: 0.55, dampingRatio: 0.8, precision: 0.001)
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    layer.shadowColor = UIColor.black.cgColor
    layer.shadowRadius = Self.shadowRadius
    layer.shadowOffset = CGSize(width: 0, height: Self.shadowOffsetY)
    layer.shadowOpacity = 0

    clipView.clipsToBounds = true
    clipView.layer.cornerCurve = .continuous
    clipView.backgroundColor = .black
    addSubview(clipView)
    clipView.addSubview(contentContainer)
    contentContainer.addSubview(content)

    shadeView.backgroundColor = .black
    shadeView.isUserInteractionEnabled = false
    shadeView.alpha = 0
    clipView.addSubview(shadeView)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func detachContent() {
    content.removeFromSuperview()
  }

  func apply(_ frame: IslandSwitcherCardFrame, contentSize: CGSize) {
    let size: CGSize = CGSize(width: max(frame.size.width, 1), height: max(frame.size.height, 1))
    let radius: CGFloat = min(frame.cornerRadius, min(size.width, size.height) / 2)
    let localBounds: CGRect = CGRect(origin: .zero, size: size)

    bounds = localBounds
    center = frame.center
    alpha = frame.alpha
    layer.zPosition = frame.zIndex

    clipView.frame = localBounds
    clipView.layer.cornerRadius = radius

    contentContainer.transform = .identity
    contentContainer.bounds = CGRect(origin: .zero, size: contentSize)
    contentContainer.center = CGPoint(x: size.width / 2, y: size.height / 2)
    contentContainer.transform = CGAffineTransform(scaleX: frame.contentScale, y: frame.contentScale)

    shadeView.frame = localBounds
    shadeView.alpha = max(frame.shadeTop, frame.shadeBottom)

    let shadow: Float = Float(frame.shadowOpacity * frame.alpha)
    layer.shadowOpacity = shadow
    layer.shadowPath = shadow > 0.005 ? UIBezierPath(roundedRect: localBounds, cornerRadius: radius).cgPath : nil
  }
}
