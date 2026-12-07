import {
  SWITCHER_HINT_EMPTY_SUBTITLE,
  SWITCHER_HINT_EMPTY_TITLE,
  SWITCHER_HINT_FADE_MS,
  SWITCHER_HINT_MESSAGES,
  SWITCHER_HINT_RESTORE_LABEL,
} from "@/constants/components/switcher-hint.const";
import { PALETTE } from "@/constants/palette.const";
import { registerComponent } from "@/utils/register-component.util";
import { GlassView } from "expo-glass-effect";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { Pressable, StyleSheet, Text, View } from "react-native";
import Animated, { FadeIn, FadeOut } from "react-native-reanimated";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import type { ISwitcherHint } from "./interface";

const SwitcherHintBase: FC<ISwitcherHint> = ({
  mode,
  isEmpty,
  onRestore,
}: ISwitcherHint) => {
  const insets = useSafeAreaInsets();
  if (isEmpty) {
    return (
      <Animated.View
        entering={FadeIn.duration(SWITCHER_HINT_FADE_MS).delay(
          SWITCHER_HINT_FADE_MS,
        )}
        exiting={FadeOut.duration(SWITCHER_HINT_FADE_MS)}
        style={styles.empty}
      >
        <View style={styles.emptyText}>
          <Text accessibilityRole="header" style={styles.emptyTitle}>
            {SWITCHER_HINT_EMPTY_TITLE}
          </Text>
          <Text style={styles.emptySubtitle}>
            {SWITCHER_HINT_EMPTY_SUBTITLE}
          </Text>
        </View>
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={SWITCHER_HINT_RESTORE_LABEL}
          onPress={onRestore}
        >
          <GlassView
            isInteractive
            colorScheme="dark"
            tintColor={PALETTE.glassTint}
            style={styles.button}
          >
            <SymbolView
              name="arrow.counterclockwise"
              size={14}
              tintColor={PALETTE.text}
              weight="semibold"
            />
            <Text style={styles.buttonLabel}>
              {SWITCHER_HINT_RESTORE_LABEL}
            </Text>
          </GlassView>
        </Pressable>
      </Animated.View>
    );
  }
  return (
    <View
      pointerEvents="none"
      style={[styles.footer, { bottom: insets.bottom + 12 }]}
    >
      <Animated.Text
        key={mode}
        entering={FadeIn.duration(SWITCHER_HINT_FADE_MS)}
        exiting={FadeOut.duration(SWITCHER_HINT_FADE_MS)}
        style={styles.hint}
      >
        {SWITCHER_HINT_MESSAGES[mode]}
      </Animated.Text>
    </View>
  );
};

const styles = StyleSheet.create({
  footer: {
    position: "absolute",
    left: 0,
    right: 0,
    alignItems: "center",
  },
  hint: {
    position: "absolute",
    color: PALETTE.textMuted,
    fontSize: 13,
    fontWeight: "600",
    letterSpacing: 0.2,
  },
  empty: {
    position: "absolute",
    top: 0,
    right: 0,
    bottom: 0,
    left: 0,
    alignItems: "center",
    justifyContent: "center",
    paddingHorizontal: 32,
    gap: 20,
  },
  emptyText: {
    alignItems: "center",
    gap: 4,
  },
  emptyTitle: {
    color: PALETTE.backgroundDeep,
    fontSize: 20,
    lineHeight: 25,
    fontWeight: "600",
    letterSpacing: -0.3,
    textAlign: "center",
  },
  emptySubtitle: {
    color: PALETTE.textDarkMuted,
    fontSize: 15,
    lineHeight: 20,
    fontWeight: "400",
    textAlign: "center",
  },
  button: {
    flexDirection: "row",
    alignItems: "center",
    gap: 8,
    paddingHorizontal: 20,
    paddingVertical: 12,
    borderRadius: 999,
  },
  buttonLabel: {
    color: PALETTE.text,
    fontSize: 15,
    lineHeight: 20,
    fontWeight: "600",
  },
});

const SwitcherHint = registerComponent("SwitcherHint", SwitcherHintBase);

export { SwitcherHint };
