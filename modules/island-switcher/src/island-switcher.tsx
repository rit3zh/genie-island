import { requireNativeView } from "expo";
import { Children, type ComponentType, type FC } from "react";
import { StyleSheet, View } from "react-native";
import {
  ISLAND_SWITCHER_DEFAULT_MODE,
  ISLAND_SWITCHER_EMPTY_CONFIG,
  ISLAND_SWITCHER_EMPTY_LABELS,
  ISLAND_SWITCHER_NATIVE_NAME,
} from "./constants/island-switcher.const";
import type {
  IIslandSwitcher,
  INativeIslandSwitcher,
} from "./interface";
import { registerComponent } from "./utils/register-component.util";
import { resolveConfig } from "./utils/resolve-config.util";

const NativeIslandSwitcher: ComponentType<INativeIslandSwitcher> =
  requireNativeView<INativeIslandSwitcher>(ISLAND_SWITCHER_NATIVE_NAME);

const IslandSwitcherBase: FC<IIslandSwitcher> = ({
  ref,
  children,
  mode = ISLAND_SWITCHER_DEFAULT_MODE,
  dismissEnabled = true,
  hapticsEnabled = true,
  labels = ISLAND_SWITCHER_EMPTY_LABELS,
  config = ISLAND_SWITCHER_EMPTY_CONFIG,
  onModeChange,
  onIndexChange,
  onDismiss,
  style,
}) => (
  <NativeIslandSwitcher
    ref={ref}
    mode={mode}
    dismissEnabled={dismissEnabled}
    hapticsEnabled={hapticsEnabled}
    labels={labels}
    config={resolveConfig(config)}
    onModeChange={(event) => onModeChange?.(event.nativeEvent.mode)}
    onIndexChange={(event) =>
      onIndexChange?.(event.nativeEvent.index)
    }
    onDismiss={(event) => onDismiss?.(event.nativeEvent.index)}
    style={[styles.container, style]}
  >
    {Children.map(children, (child) => (
      <View collapsable={false} style={styles.page}>
        {child}
      </View>
    ))}
  </NativeIslandSwitcher>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
  page: {
    position: "absolute",
    top: 0,
    right: 0,
    bottom: 0,
    left: 0,
    overflow: "hidden",
  },
});

const IslandSwitcher = registerComponent("IslandSwitcher", IslandSwitcherBase);

export { IslandSwitcher };
