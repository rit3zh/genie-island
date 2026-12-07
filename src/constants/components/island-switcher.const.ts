import type { TIslandSwitcherConfig } from "@/modules/island-switcher";

const ISLAND_SWITCHER_CONFIG: TIslandSwitcherConfig = {
  carousel: {
    scale: 0.84,
    gap: 14,
    offsetY: 18,
    sideScale: 0.06,
    sideShade: 0.12,
    shadowOpacity: 0.25,
  },

  stack: {
    scale: 0.68,
    offsetY: 0,
    focusShift: 0,
    forwardGap: 12,
    peek: 0.14,
    tail: 0.08,
    depthScale: 0.015,
    depthShade: 0.13,
    shadowOpacity: 0.45,
    visibleDepth: 4,
    dragSpacing: 1,
    labelGap: 22,
    labelInset: 0.115,
  },

  motion: {
    scrollFollowResponse: 0.07,
    scrollResponse: 0.4,
    scrollDamping: 0.92,
    carouselProjection: 0.14,
    stackProjection: 0.3,
    edgeResistance: 0.6,

    modeResponse: 0.46,
    modeStagger: 0.025,
    modeDamping: 0.9,

    slotResponse: 0.5,
    slotDamping: 0.88,

    appearResponse: 0.55,
    appearStagger: 0.05,
    appearDamping: 0.8,
    appearScale: 0.9,
    appearOffset: 46,

    dragResponse: 0.12,
    driftFollow: 0.5,
    sinkLimit: 200,
    flingVelocity: 700,
    commitResponse: 0.5,
    commitDamping: 1,
    commitOvershoot: 1.1,
    commitVelocityLimit: 2000,
    programmaticResponse: 0.6,
    cancelResponse: 0.5,
    cancelDamping: 0.8,
    maxTextureScale: 2.4,

    gulpImpulse: 3.5,
    gulpResponse: 0.46,
    gulpDamping: 0.58,
  },

  genie: {
    commitProgress: 0.5,
    absorbProgress: 0.97,
    engageEnd: 0.06,

    formEnd: 0.18,
    funnelLength: 0.65,
    funnelFollow: 0.85,
    neckRatio: 0.5,
    baseShrink: 1,
    shrinkStart: 0.2,

    topLead: 1,
    bottomLag: 1.6,
    stretch: 0.35,

    contactReach: 120,
    gooMin: 6,
    gooMax: 22,
    gooEnd: 30,
    fillStart: 0.7,
    fillAmount: 1,

    blurMax: 5,
    blurReach: 200,
    meltSoftness: 100,
    darkStart: 0.45,
    darkEnd: 0.9,

    swellWidth: 0.1,
    swellHeight: 0.08,
    gulpWidth: 0.14,
    gulpHeight: 0.2,
    sinkScaleLimit: 0.08,
  },

  emerge: {
    enabled: true,

    wobbleDuration: 0.6,
    wobbleCycles: 2.5,
    wobbleAmplitude: 9,

    emitResponse: 0.7,
    emitDamping: 1,
    emitThrow: 0.2,
    pourRelease: 0.5,
    rippleStart: 0.95,

    deckStart: 0.06,
    deckStagger: 0.05,
    deckResponse: 0.62,
    deckDamping: 1,
    deckScale: 0.94,

    glowIntensity: 1,
    glowReach: 14,
    glowFade: 1.6,

    rippleAmplitude: 14,
    rippleFrequency: 15,
    rippleDecay: 8,
    rippleSpeed: 1200,
    rippleLight: 0.3,
    cardRipple: 1,
  },
};

export { ISLAND_SWITCHER_CONFIG };
