import type { ReactNode, Ref } from "react";
import type { NativeSyntheticEvent, StyleProp, ViewStyle } from "react-native";

type TIslandSwitcherMode = "carousel" | "stack";
type TModeChangePayload = {
  mode: TIslandSwitcherMode;
};
type TIndexChangePayload = {
  index: number;
};
type TDismissPayload = {
  index: number;
};
type TModeChangeEvent = NativeSyntheticEvent<TModeChangePayload>;
type TIndexChangeEvent = NativeSyntheticEvent<TIndexChangePayload>;
type TDismissEvent = NativeSyntheticEvent<TDismissPayload>;
type TIslandSwitcherCarouselConfig = {
  scale: number;
  gap: number;
  offsetY: number;
  sideScale: number;
  sideShade: number;
  shadowOpacity: number;
};
type TIslandSwitcherStackConfig = {
  scale: number;
  offsetY: number;
  focusShift: number;
  forwardGap: number;
  peek: number;
  tail: number;
  depthScale: number;
  depthShade: number;
  shadowOpacity: number;
  visibleDepth: number;
  dragSpacing: number;
  labelGap: number;
  labelInset: number;
};
type TIslandSwitcherMotionConfig = {
  scrollFollowResponse: number;
  scrollResponse: number;
  scrollDamping: number;
  carouselProjection: number;
  stackProjection: number;
  edgeResistance: number;
  modeResponse: number;
  modeStagger: number;
  modeDamping: number;
  slotResponse: number;
  slotDamping: number;
  appearResponse: number;
  appearStagger: number;
  appearDamping: number;
  appearScale: number;
  appearOffset: number;
  commitResponse: number;
  commitDamping: number;
  commitOvershoot: number;
  programmaticResponse: number;
  cancelResponse: number;
  cancelDamping: number;
  flingVelocity: number;
  driftFollow: number;
  sinkLimit: number;
  gulpImpulse: number;
  gulpResponse: number;
  gulpDamping: number;
  dragResponse: number;
  commitVelocityLimit: number;
  maxTextureScale: number;
};
type TIslandSwitcherGenieConfig = {
  commitProgress: number;
  absorbProgress: number;
  engageEnd: number;
  formEnd: number;
  funnelLength: number;
  funnelFollow: number;
  neckRatio: number;
  topLead: number;
  bottomLag: number;
  stretch: number;
  baseShrink: number;
  shrinkStart: number;
  contactReach: number;
  gooMin: number;
  gooMax: number;
  gooEnd: number;
  fillStart: number;
  fillAmount: number;
  blurMax: number;
  blurReach: number;
  meltSoftness: number;
  darkStart: number;
  darkEnd: number;
  swellWidth: number;
  swellHeight: number;
  gulpWidth: number;
  gulpHeight: number;
  sinkScaleLimit: number;
};
type TIslandSwitcherEmergeConfig = {
  enabled: boolean;
  wobbleDuration: number;
  wobbleCycles: number;
  wobbleAmplitude: number;
  emitResponse: number;
  emitDamping: number;
  emitThrow: number;
  pourRelease: number;
  rippleStart: number;
  deckStart: number;
  deckStagger: number;
  deckResponse: number;
  deckDamping: number;
  deckScale: number;
  glowIntensity: number;
  glowReach: number;
  glowFade: number;
  rippleAmplitude: number;
  rippleFrequency: number;
  rippleDecay: number;
  rippleSpeed: number;
  rippleLight: number;
  cardRipple: number;
};
type TIslandSwitcherLabel = {
  title: string;
  symbol?: string;
  tint?: string;
  colors?: readonly string[];
};
type TIslandSwitcherConfig = {
  carousel?: Partial<TIslandSwitcherCarouselConfig>;
  stack?: Partial<TIslandSwitcherStackConfig>;
  motion?: Partial<TIslandSwitcherMotionConfig>;
  genie?: Partial<TIslandSwitcherGenieConfig>;
  emerge?: Partial<TIslandSwitcherEmergeConfig>;
};
type TIslandSwitcherResolvedConfig = {
  carousel: TIslandSwitcherCarouselConfig;
  stack: TIslandSwitcherStackConfig;
  motion: TIslandSwitcherMotionConfig;
  genie: TIslandSwitcherGenieConfig;
  emerge: TIslandSwitcherEmergeConfig;
};
interface IIslandSwitcherRef {
  dismiss: (index: number) => Promise<void>;
}
interface IIslandSwitcher {
  ref?: Ref<IIslandSwitcherRef>;
  children?: ReactNode;
  mode?: TIslandSwitcherMode;
  dismissEnabled?: boolean;
  hapticsEnabled?: boolean;
  labels?: readonly TIslandSwitcherLabel[];
  config?: TIslandSwitcherConfig;
  onModeChange?: (mode: TIslandSwitcherMode) => void;
  onIndexChange?: (index: number) => void;
  onDismiss?: <T extends number>(index: T) => void;
  style?: StyleProp<ViewStyle>;
}
interface INativeIslandSwitcher {
  ref?: Ref<IIslandSwitcherRef>;
  children?: ReactNode;
  mode: TIslandSwitcherMode;
  dismissEnabled: boolean;
  hapticsEnabled: boolean;
  labels: readonly TIslandSwitcherLabel[];
  config: TIslandSwitcherResolvedConfig;
  onModeChange: (event: TModeChangeEvent) => void;
  onIndexChange: (event: TIndexChangeEvent) => void;
  onDismiss: (event: TDismissEvent) => void;
  style?: StyleProp<ViewStyle>;
}

export {
  type IIslandSwitcher,
  type IIslandSwitcherRef,
  type INativeIslandSwitcher,
  type TDismissEvent,
  type TIndexChangeEvent,
  type TIslandSwitcherCarouselConfig,
  type TIslandSwitcherConfig,
  type TIslandSwitcherEmergeConfig,
  type TIslandSwitcherGenieConfig,
  type TIslandSwitcherLabel,
  type TIslandSwitcherMode,
  type TIslandSwitcherMotionConfig,
  type TIslandSwitcherResolvedConfig,
  type TIslandSwitcherStackConfig,
  type TModeChangeEvent,
};
