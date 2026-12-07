//
//  IslandSwitcherCardHeader.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import UIKit

final class IslandSwitcherCardHeader: UIView {
  private static let iconSize: CGFloat = 28
  private static let spacing: CGFloat = 8

  private let iconView: UIView = UIView()
  private let gradientLayer: CAGradientLayer = CAGradientLayer()
  private let symbolView: UIImageView = UIImageView()
  private let titleLabel: UILabel = UILabel()
  private var titleWidth: CGFloat = 0
  private var hasContent: Bool = false

  init() {
    super.init(frame: .zero)
    isUserInteractionEnabled = false
    isHidden = true

    iconView.layer.cornerRadius = Self.iconSize * 0.225
    iconView.layer.cornerCurve = .continuous
    iconView.clipsToBounds = true
    iconView.layer.addSublayer(gradientLayer)
    symbolView.contentMode = .center
    iconView.addSubview(symbolView)
    addSubview(iconView)

    titleLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
    titleLabel.textColor = .white
    addSubview(titleLabel)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func configure(_ label: IslandSwitcherLabel?) {
    guard let label, !label.title.isEmpty || !label.symbol.isEmpty else {
      hasContent = false
      isHidden = true
      return
    }
    hasContent = true
    titleLabel.text = label.title
    titleWidth = ceil(titleLabel.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: 24)).width)

    let colors: [UIColor] = label.colors.isEmpty ? [UIColor(white: 0.25, alpha: 1)] : label.colors
    gradientLayer.colors = (colors.count == 1 ? [colors[0], colors[0]] : colors).map(\.cgColor)
    let configuration: UIImage.SymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
    symbolView.image = label.symbol.isEmpty ? nil : UIImage(systemName: label.symbol, withConfiguration: configuration)
    symbolView.tintColor = label.tint

    let iconFrame: CGRect = CGRect(x: 0, y: 0, width: Self.iconSize, height: Self.iconSize)
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    iconView.frame = iconFrame
    gradientLayer.frame = iconFrame
    symbolView.frame = iconFrame
    titleLabel.frame = CGRect(x: Self.iconSize + Self.spacing, y: 0, width: titleWidth, height: Self.iconSize)
    bounds = CGRect(x: 0, y: 0, width: Self.iconSize + Self.spacing + titleWidth, height: Self.iconSize)
    CATransaction.commit()
  }

  func apply(
    above frame: IslandSwitcherCardFrame,
    offset: CGFloat,
    visibility: CGFloat,
    lift: CGFloat,
    config: IslandSwitcherStackConfig
  ) {
    let depth: CGFloat = max(-offset, 0)
    let opacity: CGFloat = visibility * max(0, 1 - depth * 0.22)
    guard hasContent, opacity > 0.01 else {
      if !isHidden { isHidden = true }
      return
    }
    if isHidden { isHidden = false }
    let cardLeft: CGFloat = frame.center.x - frame.size.width / 2
    let cardTop: CGFloat = frame.center.y - frame.size.height / 2
    let left: CGFloat = cardLeft + frame.size.width * config.labelInset
    let centerY: CGFloat = cardTop - config.labelGap + (lift < 0 ? lift : lift * 0.5)
    center = CGPoint(x: left + bounds.width / 2, y: centerY)
    alpha = opacity
    titleLabel.alpha = IslandSwitcherMath.clamp(1 + offset * 1.5, 0, 1)
    layer.zPosition = frame.zIndex + 0.5
  }
}
