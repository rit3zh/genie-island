//
//  IslandSwitcherView.swift
//  Pods
//
//  Created by rit3zh CX on 12/8/26.
//

import ExpoModulesCore
import UIKit

private enum IslandSwitcherInteraction {
  case none
  case scrolling(origin: CGFloat)
  case dismissing(card: IslandSwitcherCard)
}

final class IslandSwitcherView: ExpoView {
  let onModeChange: EventDispatcher = EventDispatcher()
  let onIndexChange: EventDispatcher = EventDispatcher()
  let onDismiss: EventDispatcher = EventDispatcher()

  var dismissEnabled: Bool = true
  var hapticsEnabled: Bool = true
  var labels: [IslandSwitcherLabel] = [] {
    didSet {
      applyLabels()
      render()
    }
  }
  var config: IslandSwitcherConfig = IslandSwitcherConfig() {
    didSet {
      render()
      startAnimating()
    }
  }

  private var cards: [IslandSwitcherCard] = []
  private var mode: IslandSwitcherMode = .carousel
  private var position: IslandSwitcherSpring = IslandSwitcherSpring(value: 0, response: 0.42, dampingRatio: 0.9, precision: 0.0005)
  private var gulp: IslandSwitcherSpring = IslandSwitcherSpring(value: 0, response: 0.46, dampingRatio: 0.58, precision: 0.0005)
  private var presence: IslandSwitcherSpring = IslandSwitcherSpring(value: 0, response: 0.3, dampingRatio: 1, precision: 0.002)
  private var interaction: IslandSwitcherInteraction = .none
  private var displayLink: CADisplayLink?
  private var lastTimestamp: CFTimeInterval = 0
  private var hasLaidOut: Bool = false
  private var reportedIndex: Int = -1
  private var thresholdCrossed: Bool = false
  private var appearOrder: Int = 0
  private var cutout: IslandSwitcherCutout?
  private var islandRect: CGRect = .zero
  private var genieCard: IslandSwitcherCard?
  private var genieHasTexture: Bool = false
  private var preparedCard: IslandSwitcherCard?
  private var isOverlayVisible: Bool = false
  private var genieFill: CGFloat = 0

  private var emergeClock: CGFloat?
  private var emittedAt: CGFloat?
  private var emergePeak: Int = 0
  private var emergeHaptics: Int = 0
  private var hero: IslandSwitcherCard?
  private var rippleClock: CGFloat?
  private var rippleOrigin: CGPoint = .zero
  private var backdropAttempted: Bool = false
  private var rippleFired: Bool = false
  private var releaseClock: CGFloat?

  private let genieView: IslandSwitcherGenieView?
  private let rippleBackdrop: IslandSwitcherRippleView?
  private let emitFeedback: UIImpactFeedbackGenerator = UIImpactFeedbackGenerator(style: .light)
  private let thresholdFeedback: UIImpactFeedbackGenerator = UIImpactFeedbackGenerator(style: .soft)
  private let absorbFeedback: UIImpactFeedbackGenerator = UIImpactFeedbackGenerator(style: .rigid)
  private let selectionFeedback: UISelectionFeedbackGenerator = UISelectionFeedbackGenerator()

  required init(appContext: AppContext? = nil) {
    genieView = IslandSwitcherGenieView(frame: .zero, context: IslandSwitcherMetalContext.shared)
    rippleBackdrop = IslandSwitcherRippleView(frame: .zero, context: IslandSwitcherMetalContext.shared)
    super.init(appContext: appContext)
    clipsToBounds = false
    if let rippleBackdrop {
      rippleBackdrop.layer.zPosition = -1_000_000
      insertSubview(rippleBackdrop, at: 0)
    }
    if let genieView {
      genieView.layer.zPosition = 100_000
      addSubview(genieView)
    }

    let pan: UIPanGestureRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
    pan.maximumNumberOfTouches = 1
    addGestureRecognizer(pan)

    let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
    addGestureRecognizer(tap)
  }

  deinit {
    displayLink?.invalidate()
  }

  override func mountChildComponentView(_ childComponentView: UIView, index: Int) {
    let insertion: Int = min(max(index, 0), cards.count)
    let aliveBefore: Int = cards[..<insertion].filter(\.isAlive).count
    let animated: Bool = hasLaidOut && window != nil
    let emerging: Bool = animated && waitInIsland()
    let card: IslandSwitcherCard = IslandSwitcherCard(
      content: childComponentView,
      slot: CGFloat(aliveBefore),
      blend: mode == .stack ? 1 : 0,
      appear: animated ? 0 : 1
    )
    if emerging {
      card.phase = .emerging
    }
    cards.insert(card, at: insertion)
    addSubview(card)
    addSubview(card.header)
    applyLabels()
    if let genieView { bringSubviewToFront(genieView) }
    if animated && !emerging {
      card.appear.animate(
        to: 1,
        response: config.motion.appearResponse + CGFloat(min(appearOrder, 6)) * config.motion.appearStagger,
        dampingRatio: config.motion.appearDamping
      )
      appearOrder += 1
      DispatchQueue.main.async { [weak self] in
        self?.appearOrder = 0
      }
    }
    assignSlots(animated: animated, exempt: card)
    render()
    startAnimating()
  }

  override func unmountChildComponentView(_ childComponentView: UIView, index: Int) {
    guard let cardIndex = cards.firstIndex(where: { $0.content === childComponentView }) else {
      childComponentView.removeFromSuperview()
      return
    }
    let card: IslandSwitcherCard = cards.remove(at: cardIndex)
    if case .dismissing(let active) = interaction, active === card {
      interaction = .none
    }
    if genieCard === card {
      releaseGenie()
    }
    if hero === card {
      hero = nil
    }
    card.texture = nil
    card.detachContent()
    card.removeFromSuperview()
    card.header.removeFromSuperview()
    applyLabels()
    if card.isAlive {
      assignSlots(animated: hasLaidOut, exempt: nil)
    }
    render()
    startAnimating()
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    genieView?.frame = bounds
    rippleBackdrop?.frame = bounds
    refreshIsland()
    if !hasLaidOut && bounds.width > 0 && bounds.height > 0 {
      hasLaidOut = true
      assignSlots(animated: false, exempt: nil)
    }
    render()
  }

  override func didMoveToWindow() {
    super.didMoveToWindow()
    if window == nil {
      stopAnimating()
    } else {
      cutout = nil
      setNeedsLayout()
      startAnimating()
    }
  }

  override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
    super.touchesBegan(touches, with: event)
    guard dismissEnabled, genieCard == nil, !isEmerging, !isSceneActive, let touch = touches.first, let card = card(at: touch.location(in: self)) else { return }
    prepareTexture(for: card)
  }

  override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
    guard gestureRecognizer.view === self else {
      return super.gestureRecognizerShouldBegin(gestureRecognizer)
    }
    return !aliveCards.isEmpty && !isEmerging
  }

  func setMode(_ newMode: IslandSwitcherMode, animated: Bool, emit: Bool) {
    guard newMode != mode else { return }
    mode = newMode
    let target: CGFloat = newMode == .stack ? 1 : 0
    let focus: CGFloat = position.target
    for card in cards {
      if animated {
        let distance: CGFloat = min(abs(card.slot.target - focus), 4)
        card.blend.animate(
          to: target,
          response: config.motion.modeResponse + distance * config.motion.modeStagger,
          dampingRatio: config.motion.modeDamping
        )
      } else {
        card.blend.snap(to: target)
      }
    }
    settlePosition(on: clampedIndex(position.target.rounded()), velocity: nil)
    if emit {
      onModeChange(["mode": newMode.rawValue])
      if hapticsEnabled { selectionFeedback.selectionChanged() }
    }
    render()
    startAnimating()
  }

  func dismiss(at index: Int) {
    let alive: [IslandSwitcherCard] = aliveCards
    guard alive.indices.contains(index), genieCard == nil, !isEmerging, !isSceneActive, case .none = interaction else { return }
    let card: IslandSwitcherCard = alive[index]
    beginGenie(card)
    commit(card, velocity: 0, response: config.motion.programmaticResponse)
    render()
    startAnimating()
  }

  private func applyLabels() {
    for (index, card) in cards.enumerated() {
      card.header.configure(index < labels.count ? labels[index] : nil)
    }
  }

  private var aliveCards: [IslandSwitcherCard] {
    cards.filter(\.isAlive)
  }

  private var layoutContext: IslandSwitcherLayoutContext {
    IslandSwitcherLayoutContext(
      size: bounds.size,
      displayCornerRadius: cutout?.displayCornerRadius ?? 44,
      carousel: config.carousel,
      stack: config.stack
    )
  }

  private var pixelScale: CGFloat {
    genieView?.pixelScale ?? window?.screen.scale ?? UIScreen.main.scale
  }

  private func clampedIndex(_ value: CGFloat) -> CGFloat {
    IslandSwitcherMath.clamp(value, 0, CGFloat(max(aliveCards.count - 1, 0)))
  }

  private func assignSlots(animated: Bool, exempt: IslandSwitcherCard?) {
    for (index, card) in aliveCards.enumerated() {
      let slot: CGFloat = CGFloat(index)
      if animated && card !== exempt {
        if card.slot.target != slot {
          card.slot.animate(to: slot, response: config.motion.slotResponse, dampingRatio: config.motion.slotDamping)
        }
      } else {
        card.slot.snap(to: slot)
      }
    }
    let clamped: CGFloat = clampedIndex(position.target.rounded())
    if animated {
      if clamped != position.target { settlePosition(on: clamped, velocity: nil) }
    } else {
      position.snap(to: clamped)
      reportIndex()
    }
  }

  private func settlePosition(on target: CGFloat, velocity: CGFloat?) {
    position.animate(to: target, velocity: velocity, response: config.motion.scrollResponse, dampingRatio: config.motion.scrollDamping)
    reportIndex()
  }

  private func reportIndex() {
    let index: Int = Int(position.target.rounded())
    guard index != reportedIndex else { return }
    let isFirstReport: Bool = reportedIndex < 0
    reportedIndex = index
    onIndexChange(["index": index])
    if hapticsEnabled && !isFirstReport && hasLaidOut {
      selectionFeedback.selectionChanged()
    }
  }

  private func refreshIsland() {
    guard let window else { return }
    let screen: UIScreen = window.windowScene?.screen ?? UIScreen.main
    if cutout == nil {
      cutout = IslandSwitcherCutout.detect(screen: screen, safeTop: window.safeAreaInsets.top)
    }
    guard let cutout else { return }
    let inWindow: CGRect = window.convert(cutout.screenFrame, from: screen.coordinateSpace)
    islandRect = convert(inWindow, from: window)
  }

  private func card(at point: CGPoint) -> IslandSwitcherCard? {
    aliveCards
      .filter { !$0.isMorphing && $0.presentedAlpha > 0.05 }
      .sorted { $0.layer.zPosition > $1.layer.zPosition }
      .first { $0.frame.contains(point) }
  }

  private func baseFrame(for card: IslandSwitcherCard, context: IslandSwitcherLayoutContext) -> IslandSwitcherCardFrame {
    let offset: CGFloat = card.slot.value - position.value
    let carousel: IslandSwitcherCardFrame = IslandSwitcherLayout.carousel(offset, slot: card.slot.value, context: context)
    let stack: IslandSwitcherCardFrame = IslandSwitcherLayout.stack(-offset, slot: card.slot.value, context: context)
    var frame: IslandSwitcherCardFrame = carousel.interpolated(to: stack, amount: card.blend.value)
    let appear: CGFloat = card.appear.value
    if appear < 1 {
      let from: CGFloat = card.isDealt ? config.emerge.deckScale : config.motion.appearScale
      let scale: CGFloat = IslandSwitcherMath.lerp(from, 1, appear)
      frame.size = CGSize(width: frame.size.width * scale, height: frame.size.height * scale)
      frame.contentScale *= scale
      frame.cornerRadius *= scale
      if !card.isDealt {
        frame.center.y += (1 - appear) * config.motion.appearOffset
      }
      frame.alpha *= IslandSwitcherMath.clamp(appear, 0, 1)
    }
    return frame
  }

  private func restingFrame(for card: IslandSwitcherCard, context: IslandSwitcherLayoutContext) -> IslandSwitcherCardFrame {
    let offset: CGFloat = card.slot.target - position.target
    let carousel: IslandSwitcherCardFrame = IslandSwitcherLayout.carousel(offset, slot: card.slot.target, context: context)
    let stack: IslandSwitcherCardFrame = IslandSwitcherLayout.stack(-offset, slot: card.slot.target, context: context)
    return carousel.interpolated(to: stack, amount: card.blend.target)
  }

  private func render() {
    guard bounds.width > 0, bounds.height > 0 else { return }
    let context: IslandSwitcherLayoutContext = layoutContext
    var genieBase: IslandSwitcherCardFrame?
    let sceneActive: Bool = isSceneActive
    var scene: [(card: IslandSwitcherCard, frame: IslandSwitcherCardFrame)] = []

    CATransaction.begin()
    CATransaction.setDisableActions(true)
    for card in cards where card.isAlive {
      var frame: IslandSwitcherCardFrame = card.frozenFrame ?? baseFrame(for: card, context: context)
      card.presentedAlpha = frame.alpha
      var headerFrame: IslandSwitcherCardFrame = frame
      if let clock = rippleClock {
        let anchor: CGPoint = CGPoint(x: frame.center.x, y: frame.center.y - frame.size.height / 2)
        let shift: CGPoint = IslandSwitcherEmerge.rippleOffset(
          at: anchor, origin: rippleOrigin, time: clock, size: bounds.size, config: config.emerge
        )
        headerFrame.center = CGPoint(x: frame.center.x + shift.x, y: frame.center.y + shift.y)
      }
      let lift: CGFloat = card.lift.value
      card.header.apply(
        above: headerFrame,
        offset: position.value - card.slot.value,
        visibility: IslandSwitcherMath.clamp(card.blend.value, 0, 1) * frame.alpha * IslandSwitcherMath.clamp(1 + lift / 70, 0, 1),
        lift: lift,
        config: config.stack
      )
      if card === genieCard {
        genieBase = frame
        if genieHasTexture && preparedCard === card {
          frame.alpha = 0
        } else {
          frame = genieState(base: frame, card: card).fallback
        }
      } else if sceneActive && card.texture != nil && (frame.alpha > 0.001 || card === hero) {
        scene.append((card, frame))
        frame.alpha = 0
      } else if card === hero && card.phase == .emerging {
        frame = genieState(base: frame, card: card).fallback
      }
      card.apply(frame, contentSize: bounds.size)
    }
    let absorbed: IslandSwitcherCard? = renderGenie(base: genieBase, scene: sceneActive ? scene : nil)
    renderRipple()
    CATransaction.commit()

    if let absorbed {
      absorb(absorbed)
    }
  }

  private func genieState(
    base: IslandSwitcherCardFrame?,
    card: IslandSwitcherCard?,
    textureSize: CGSize? = nil
  ) -> IslandSwitcherGenieState {
    let isPouring: Bool = card != nil && card === hero && card?.phase == .emerging
    return IslandSwitcherGenie.state(
      config: config.genie,
      base: base,
      lift: card?.lift.value ?? 0,
      drift: card?.drift.value ?? 0,
      travel: card?.travel ?? 1,
      island: islandRect,
      gulp: gulp.value,
      presence: cutout?.kind == IslandSwitcherCutoutKind.none ? IslandSwitcherMath.clamp(presence.value, 0, 1) : 1,
      pose: islandPose(),
      formEnd: isPouring ? config.emerge.pourRelease : nil,
      viewSize: bounds.size,
      pixelScale: pixelScale,
      textureSize: textureSize ?? genieView?.textureSize ?? .zero
    )
  }

  private func renderGenie(
    base: IslandSwitcherCardFrame?,
    scene: [(card: IslandSwitcherCard, frame: IslandSwitcherCardFrame)]?
  ) -> IslandSwitcherCard? {
    let card: IslandSwitcherCard? = base == nil ? nil : genieCard
    let state: IslandSwitcherGenieState = genieState(base: base, card: card)
    let progress: CGFloat = card == nil ? 0 : state.progress
    genieFill = card == nil ? 0 : state.fill
    let engaged: Bool = progress > 0.004 || gulp.energy > 0.01 || emergeClock != nil || rippleClock != nil || releaseClock != nil
    let presenceTarget: CGFloat = engaged ? 1 : 0
    if presence.target != presenceTarget {
      presence.animate(to: presenceTarget)
    }

    if let scene, let genieView {
      if !isOverlayVisible {
        genieView.isHidden = false
        isOverlayVisible = true
      }
      genieView.draw(scene: sceneLayers(scene))
      return nil
    }

    let needsOverlay: Bool = genieView != nil && ((card != nil && genieHasTexture) || engaged || presence.value > 0.01)
    if needsOverlay, let genieView {
      if !isOverlayVisible {
        genieView.isHidden = false
        isOverlayVisible = true
      }
      genieView.draw(state.uniforms, region: state.region)
    } else if isOverlayVisible {
      genieView?.isHidden = true
      isOverlayVisible = false
    }

    if let card, card.phase == .committing, progress >= config.genie.absorbProgress {
      return card
    }
    return nil
  }

  private func beginGenie(_ card: IslandSwitcherCard) {
    if let current = genieCard, current !== card {
      current.phase = .idle
      current.lift.snap(to: 0)
      current.drift.snap(to: 0)
      releaseGenie()
    }
    let base: IslandSwitcherCardFrame = baseFrame(for: card, context: layoutContext)
    card.travel = IslandSwitcherGenie.travel(from: base, island: islandRect)
    if genieCard !== card {
      prepareTexture(for: card)
      genieCard = card
    }
    if hapticsEnabled {
      thresholdFeedback.prepare()
      absorbFeedback.prepare()
    }
  }

  private func prepareTexture(for card: IslandSwitcherCard) {
    guard preparedCard !== card || !genieHasTexture else { return }
    let base: IslandSwitcherCardFrame = baseFrame(for: card, context: layoutContext)
    let scale: CGFloat = min(max(base.contentScale * pixelScale, 1), config.motion.maxTextureScale)
    genieHasTexture = genieView?.capture(card.content, scale: scale) ?? false
    preparedCard = card
  }

  private func releaseGenie() {
    genieCard?.frozenFrame = nil
    genieCard = nil
    preparedCard = nil
    genieHasTexture = false
    genieView?.releaseTexture()
  }

  private func commit(_ card: IslandSwitcherCard, velocity: CGFloat, response: CGFloat) {
    card.phase = .committing
    card.frozenFrame = baseFrame(for: card, context: layoutContext)
    card.lift.animate(
      to: -card.travel * max(config.motion.commitOvershoot, 1),
      velocity: velocity,
      response: response,
      dampingRatio: config.motion.commitDamping
    )
    card.drift.animate(to: 0, response: response, dampingRatio: 1)
  }

  private func absorb(_ card: IslandSwitcherCard) {
    guard card.isAlive else { return }
    let removedSlot: CGFloat = card.slot.target
    let cardIndex: Int = cards.firstIndex { $0 === card } ?? -1
    card.phase = .absorbed
    card.isHidden = true
    card.header.isHidden = true
    releaseGenie()
    let carried: CGFloat = gulp.value + genieFill
    let momentum: CGFloat = gulp.velocity + config.motion.gulpImpulse
    genieFill = 0
    gulp.snap(to: carried)
    gulp.animate(to: 0, velocity: momentum, response: config.motion.gulpResponse, dampingRatio: config.motion.gulpDamping)
    if hapticsEnabled { absorbFeedback.impactOccurred(intensity: 0.9) }
    if removedSlot < position.target.rounded() {
      position.animate(to: position.target - 1, response: config.motion.slotResponse, dampingRatio: config.motion.slotDamping)
    }
    assignSlots(animated: true, exempt: nil)
    reportIndex()
    onDismiss(["index": cardIndex])
    startAnimating()
  }

  @objc private func handleTap(_ recognizer: UITapGestureRecognizer) {
    guard !isEmerging, let card = card(at: recognizer.location(in: self)) else { return }
    let slot: CGFloat = card.slot.target
    switch mode {
    case .carousel:
      if slot == position.target.rounded() {
        setMode(.stack, animated: true, emit: true)
      } else {
        settlePosition(on: slot, velocity: nil)
        startAnimating()
      }
    case .stack:
      settlePosition(on: slot, velocity: nil)
      setMode(.carousel, animated: true, emit: true)
    }
  }

  @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
    switch recognizer.state {
    case .began:
      beginPan(recognizer)
    case .changed:
      updatePan(recognizer)
    case .ended, .cancelled, .failed:
      endPan(recognizer)
    default:
      break
    }
  }

  private func beginPan(_ recognizer: UIPanGestureRecognizer) {
    let velocity: CGPoint = recognizer.velocity(in: self)
    let translation: CGPoint = recognizer.translation(in: self)
    let location: CGPoint = recognizer.location(in: self)
    let isVertical: Bool = abs(translation.y) + abs(velocity.y) * 0.02 > abs(translation.x) + abs(velocity.x) * 0.02
    let origin: CGPoint = CGPoint(x: location.x - translation.x, y: location.y - translation.y)

    guard isVertical else {
      position.hold(at: position.value)
      interaction = .scrolling(origin: position.value)
      startAnimating()
      return
    }

    let settling: IslandSwitcherCard? = genieCard?.phase == .settling ? genieCard : nil
    let target: IslandSwitcherCard? = settling ?? card(at: origin)
    guard dismissEnabled, !isSceneActive, let card = target, genieCard?.phase != .committing else {
      interaction = .none
      return
    }
    beginGenie(card)
    card.phase = .dragging
    card.dragOrigin = card.lift.value
    card.lift.hold(at: card.lift.value)
    card.drift.hold(at: card.drift.value)
    thresholdCrossed = IslandSwitcherGenie.progress(lift: card.lift.value, travel: card.travel) >= config.genie.commitProgress
    interaction = .dismissing(card: card)
    render()
    startAnimating()
  }

  private func updatePan(_ recognizer: UIPanGestureRecognizer) {
    let translation: CGPoint = recognizer.translation(in: self)
    switch interaction {
    case .none:
      return
    case .scrolling(let origin):
      let spacing: CGFloat = IslandSwitcherLayout.dragSpacing(layoutContext, mode: mode)
      let raw: CGFloat = origin + translation.x / spacing
      let upper: CGFloat = CGFloat(max(aliveCards.count - 1, 0))
      let bounded: CGFloat = IslandSwitcherMath.rubberBand(raw, lower: 0, upper: upper, dimension: config.motion.edgeResistance)
      position.animate(to: bounded, response: config.motion.scrollFollowResponse, dampingRatio: 1)
    case .dismissing(let card):
      let raw: CGFloat = card.dragOrigin + translation.y
      let lift: CGFloat
      if raw > 0 {
        lift = IslandSwitcherMath.rubberBand(raw, dimension: config.motion.sinkLimit)
      } else if raw < -card.travel {
        lift = -card.travel + IslandSwitcherMath.rubberBand(raw + card.travel, dimension: 60)
      } else {
        lift = raw
      }
      card.lift.animate(to: lift, response: config.motion.dragResponse, dampingRatio: 1)
      card.drift.animate(to: translation.x * config.motion.driftFollow, response: config.motion.dragResponse, dampingRatio: 1)
      let progress: CGFloat = IslandSwitcherGenie.progress(lift: lift, travel: card.travel)
      let crossed: Bool = progress >= config.genie.commitProgress
      if crossed != thresholdCrossed {
        thresholdCrossed = crossed
        if hapticsEnabled && crossed { thresholdFeedback.impactOccurred(intensity: 0.7) }
      }
    }
    if displayLink == nil { render() }
  }

  private func endPan(_ recognizer: UIPanGestureRecognizer) {
    let velocity: CGPoint = recognizer.velocity(in: self)
    switch interaction {
    case .none:
      break
    case .scrolling(let origin):
      let spacing: CGFloat = IslandSwitcherLayout.dragSpacing(layoutContext, mode: mode)
      let indexVelocity: CGFloat = velocity.x / spacing
      let projection: CGFloat = mode == .carousel ? config.motion.carouselProjection : config.motion.stackProjection
      var target: CGFloat = (position.target + indexVelocity * projection).rounded()
      if mode == .carousel {
        let start: CGFloat = origin.rounded()
        target = IslandSwitcherMath.clamp(target, start - 1, start + 1)
      }
      settlePosition(on: clampedIndex(target), velocity: indexVelocity)
    case .dismissing(let card):
      let progress: CGFloat = IslandSwitcherGenie.progress(lift: card.lift.target, travel: card.travel)
      let flung: Bool = velocity.y < -config.motion.flingVelocity && progress > 0.03
      let pushed: Bool = progress > config.genie.commitProgress && velocity.y < 450
      if recognizer.state == .ended && (flung || pushed) {
        commit(card, velocity: IslandSwitcherMath.clamp(velocity.y, -config.motion.commitVelocityLimit, -500), response: config.motion.commitResponse)
      } else {
        card.phase = .settling
        card.lift.animate(to: 0, velocity: velocity.y, response: config.motion.cancelResponse, dampingRatio: config.motion.cancelDamping)
        card.drift.animate(to: 0, velocity: velocity.x * config.motion.driftFollow, response: config.motion.cancelResponse, dampingRatio: 0.85)
      }
    }
    interaction = .none
    startAnimating()
  }

  private var isEmerging: Bool {
    emergeClock != nil
  }

  private var isSceneActive: Bool {
    (emergeClock != nil && emittedAt != nil) || rippleClock != nil
  }

  private func waitInIsland() -> Bool {
    guard config.emerge.enabled, genieView != nil else { return false }
    if emergeClock != nil && emittedAt == nil { return true }
    guard aliveCards.isEmpty else { return false }
    emergeClock = 0
    emittedAt = nil
    emergePeak = 0
    emergeHaptics = 0
    hero = nil
    backdropAttempted = false
    rippleFired = false
    if hapticsEnabled {
      thresholdFeedback.prepare()
      absorbFeedback.prepare()
      emitFeedback.prepare()
    }
    startAnimating()
    return true
  }

  private func advanceEmerge(_ deltaTime: CGFloat) {
    guard var clock = emergeClock else { return }
    let c: IslandSwitcherEmergeConfig = config.emerge
    clock += deltaTime
    emergeClock = clock

    if emittedAt == nil {
      let windUp: CGFloat = IslandSwitcherEmerge.windUp(clock, config: c)
      let peak: Int = IslandSwitcherEmerge.swayPeak(windUp: windUp, config: c)
      if peak != emergePeak {
        emergePeak = peak
        if hapticsEnabled && windUp < 0.9 {
          thresholdFeedback.impactOccurred(intensity: 0.2 + 0.45 * windUp)
        }
      }
      if windUp >= 1 { emit(at: clock) }
      return
    }

    let alive: [IslandSwitcherCard] = aliveCards
    var heroProgress: CGFloat = 0
    if let hero, hero.phase == .emerging {
      heroProgress = IslandSwitcherGenie.progress(lift: hero.lift.value, travel: hero.travel)
    }
    if !rippleFired && heroProgress <= c.rippleStart {
      rippleFired = true
      startRipple()
    }
    for card in alive where heroProgress <= c.deckStart {
      guard let delay = card.emergeDelay else { continue }
      let remaining: CGFloat = delay - deltaTime
      guard remaining <= 0 else {
        card.emergeDelay = remaining
        continue
      }
      card.emergeDelay = nil
      let slot: CGFloat = CGFloat(alive.firstIndex { $0 === card } ?? 0)
      card.slot.animate(to: slot, response: c.deckResponse, dampingRatio: c.deckDamping)
      card.appear.animate(to: 1, response: c.deckResponse * 0.75, dampingRatio: 1)
      if hapticsEnabled && emergeHaptics < 2 {
        emitFeedback.impactOccurred(intensity: 0.5 - CGFloat(emergeHaptics) * 0.15)
        emergeHaptics += 1
      }
    }

    for card in alive where card.phase == .emerging {
      if card === hero {
        if card.lift.isSettled { card.phase = .idle }
      } else if card.emergeDelay == nil && card.slot.isSettled && card.appear.isSettled {
        card.phase = .idle
        card.isDealt = false
      }
    }
    if alive.allSatisfy({ $0.phase != .emerging }) {
      emergeClock = nil
      emittedAt = nil
      hero = nil
    }
  }

  private func emit(at clock: CGFloat) {
    let c: IslandSwitcherEmergeConfig = config.emerge
    emittedAt = clock
    releaseClock = 0
    let focus: CGFloat = position.target
    let waiting: [IslandSwitcherCard] = aliveCards
      .filter { $0.phase == .emerging }
      .sorted { abs($0.slot.target - focus) < abs($1.slot.target - focus) }
    guard let first = waiting.first else { return }

    hero = first
    first.appear.snap(to: 1)
    first.drift.snap(to: 0)
    first.travel = IslandSwitcherGenie.travel(from: baseFrame(for: first, context: layoutContext), island: islandRect)
    let start: CGFloat = -first.travel * IslandSwitcherMath.clamp(config.genie.absorbProgress, 0, 1)
    let omega: CGFloat = 2 * .pi / max(c.emitResponse, 0.05)
    first.lift.snap(to: start)
    first.lift.animate(
      to: 0,
      velocity: -start * omega * IslandSwitcherMath.clamp(c.emitThrow, 0, 0.95),
      response: c.emitResponse,
      dampingRatio: c.emitDamping
    )

    for (order, card) in waiting.dropFirst().enumerated() {
      card.isDealt = true
      card.slot.snap(to: first.slot.target)
      card.appear.snap(to: 0)
      card.emergeDelay = CGFloat(order) * c.deckStagger
    }

    if hapticsEnabled { absorbFeedback.impactOccurred(intensity: 0.85) }
  }

  private func islandPose() -> IslandSwitcherIslandPose {
    let c: IslandSwitcherEmergeConfig = config.emerge
    var pose: IslandSwitcherIslandPose = IslandSwitcherIslandPose()
    pose.glowReach = c.glowReach
    if let clock = emergeClock, emittedAt == nil {
      let windUp: CGFloat = IslandSwitcherEmerge.windUp(clock, config: c)
      pose.sway = IslandSwitcherEmerge.sway(windUp: windUp, config: c)
      pose.fill = config.genie.fillAmount * IslandSwitcherMath.smoothstep(0, 1, windUp)
      pose.glow = IslandSwitcherEmerge.glow(clock: clock, emittedAt: nil, config: c)
      pose.time = clock
    } else if let release = releaseClock {
      let clock: CGFloat = c.wobbleDuration + release
      pose.glow = IslandSwitcherEmerge.glow(clock: clock, emittedAt: c.wobbleDuration, config: c)
      pose.time = clock
    }
    return pose
  }

  private func captureNextTexture() {
    guard let genieView, let clock = emergeClock ?? rippleClock, clock > 0.02 else { return }
    if !backdropAttempted, let rippleBackdrop {
      backdropAttempted = true
      if !rippleBackdrop.hasBackdrop {
        rippleBackdrop.captureBackdrop(behind: self, scale: min(pixelScale, 2))
      }
      return
    }
    let context: IslandSwitcherLayoutContext = layoutContext
    let visible: CGRect = bounds.insetBy(dx: -20, dy: -20)
    let focus: CGFloat = position.target
    let next: IslandSwitcherCard? = aliveCards
      .filter { card in
        guard card.texture == nil, !card.textureFailed, card !== genieCard else { return false }
        let rest: IslandSwitcherCardFrame = restingFrame(for: card, context: context)
        let rect: CGRect = CGRect(
          x: rest.center.x - rest.size.width / 2,
          y: rest.center.y - rest.size.height / 2,
          width: rest.size.width,
          height: rest.size.height
        )
        return rest.alpha > 0.01 && rect.intersects(visible)
      }
      .min { abs($0.slot.target - focus) < abs($1.slot.target - focus) }
    guard let card = next else { return }
    let rest: IslandSwitcherCardFrame = restingFrame(for: card, context: context)
    let scale: CGFloat = min(max(rest.contentScale * pixelScale, 1), config.motion.maxTextureScale)
    card.texture = genieView.snapshot(card.content, scale: scale)
    card.textureFailed = card.texture == nil
  }

  private func releaseCardTextures() {
    for card in cards where card.texture != nil || card.textureFailed {
      card.texture = nil
      card.textureFailed = false
    }
  }

  private func sceneLayers(_ scene: [(card: IslandSwitcherCard, frame: IslandSwitcherCardFrame)]) -> [IslandSwitcherGenieLayer] {
    let c: IslandSwitcherEmergeConfig = config.emerge
    func isPouring(_ card: IslandSwitcherCard) -> Bool { card === hero && card.phase == .emerging }
    func depth(_ item: (card: IslandSwitcherCard, frame: IslandSwitcherCardFrame)) -> CGFloat {
      if isPouring(item.card) { return .greatestFiniteMagnitude }
      return item.frame.zIndex + (item.card === hero ? 0.001 : 0)
    }
    var layers: [IslandSwitcherGenieLayer] = []
    var islandDrawn: Bool = false
    for item in scene.sorted(by: { depth($0) < depth($1) }) {
      guard let texture = item.card.texture else { continue }
      let textureSize: CGSize = CGSize(width: texture.width, height: texture.height)
      var uniforms: IslandSwitcherGenieUniforms
      if isPouring(item.card) {
        uniforms = genieState(base: item.frame, card: item.card, textureSize: textureSize).uniforms
        islandDrawn = true
      } else {
        uniforms = IslandSwitcherEmerge.cardUniforms(item.frame, viewSize: bounds.size, pixelScale: pixelScale, textureSize: textureSize)
      }
      if let clock = rippleClock {
        IslandSwitcherEmerge.applyRipple(to: &uniforms, time: clock, origin: rippleOrigin, size: bounds.size, config: c)
      }
      layers.append(IslandSwitcherGenieLayer(uniforms: uniforms, texture: texture))
    }
    if !islandDrawn {
      layers.append(IslandSwitcherGenieLayer(uniforms: genieState(base: nil, card: nil).uniforms, texture: nil))
    }
    return layers
  }

  private func startRipple() {
    guard let rippleBackdrop else { return }
    rippleOrigin = CGPoint(x: islandRect.midX, y: islandRect.midY)
    let hasBackdrop: Bool = rippleBackdrop.hasBackdrop || rippleBackdrop.captureBackdrop(behind: self, scale: min(pixelScale, 2))
    rippleBackdrop.isHidden = !hasBackdrop
    backdropAttempted = true
    rippleClock = 0
  }

  private func advanceRipple(_ deltaTime: CGFloat) {
    guard var clock = rippleClock else { return }
    clock += deltaTime
    if clock > IslandSwitcherEmerge.rippleDuration(size: bounds.size, origin: rippleOrigin, config: config.emerge) {
      stopRipple()
    } else {
      rippleClock = clock
    }
  }

  private func stopRipple() {
    rippleClock = nil
    rippleBackdrop?.isHidden = true
    rippleBackdrop?.releaseTexture()
  }

  private func renderRipple() {
    guard let clock = rippleClock, let rippleBackdrop, rippleBackdrop.hasBackdrop, !rippleBackdrop.isHidden else { return }
    rippleBackdrop.draw(
      IslandSwitcherEmerge.rippleUniforms(
        time: clock,
        origin: rippleOrigin,
        size: bounds.size,
        pixelScale: pixelScale,
        config: config.emerge
      )
    )
  }

  private func startAnimating() {
    guard displayLink == nil, window != nil else { return }
    let link: CADisplayLink = CADisplayLink(
      target: IslandSwitcherDisplayLinkProxy(self),
      selector: #selector(IslandSwitcherDisplayLinkProxy.tick(_:))
    )
    link.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
    link.add(to: .main, forMode: .common)
    displayLink = link
    lastTimestamp = 0
  }

  private func stopAnimating() {
    displayLink?.invalidate()
    displayLink = nil
  }

  fileprivate func step(_ link: CADisplayLink) {
    let now: CFTimeInterval = link.timestamp
    let deltaTime: CGFloat = lastTimestamp == 0 ? 1.0 / 120.0 : CGFloat(min(max(now - lastTimestamp, 0), 1.0 / 30.0))
    lastTimestamp = now

    var isScrolling: Bool = false
    var isDragging: Bool = false
    switch interaction {
    case .scrolling: isScrolling = true
    case .dismissing: isDragging = true
    case .none: break
    }

    position.step(deltaTime)
    gulp.step(deltaTime)
    presence.step(deltaTime)
    advanceEmerge(deltaTime)
    advanceRipple(deltaTime)
    if let release = releaseClock {
      releaseClock = release > 4 ? nil : release + deltaTime
    }
    if emergeClock != nil || rippleClock != nil {
      captureNextTexture()
    } else {
      releaseCardTextures()
    }
    for card in cards where card.isAlive {
      card.slot.step(deltaTime)
      card.blend.step(deltaTime)
      card.appear.step(deltaTime)
      card.lift.step(deltaTime)
      card.drift.step(deltaTime)
      if card.phase == .settling && card.lift.isSettled && card.drift.isSettled {
        card.phase = .idle
        if genieCard === card { releaseGenie() }
      }
    }

    render()

    let cardsAtRest: Bool = cards.allSatisfy { !$0.isAlive || ($0.isAtRest && !$0.isMorphing) }
    let isInteracting: Bool = isScrolling || isDragging
    let isIdle: Bool = !isInteracting && cardsAtRest && genieCard == nil && !isOverlayVisible
      && emergeClock == nil && rippleClock == nil && releaseClock == nil
    if isIdle && position.isSettled && gulp.isSettled && presence.isSettled {
      stopAnimating()
    }
  }
}

private final class IslandSwitcherDisplayLinkProxy: NSObject {
  private weak var view: IslandSwitcherView?

  init(_ view: IslandSwitcherView) {
    self.view = view
  }

  @objc func tick(_ link: CADisplayLink) {
    guard let view else {
      link.invalidate()
      return
    }
    view.step(link)
  }
}
