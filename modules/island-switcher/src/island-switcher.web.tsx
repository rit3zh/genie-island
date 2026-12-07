import { Children, type FC } from "react";
import {
  ScrollView,
  StyleSheet,
  View,
  useWindowDimensions,
} from "react-native";
import type { IIslandSwitcher } from "./interface";
import { registerComponent } from "./utils/register-component.util";

const IslandSwitcherBase: FC<IIslandSwitcher> = ({
  children,
  style,
}) => {
  const dimensions = useWindowDimensions();
  return (
    <ScrollView horizontal pagingEnabled style={[styles.container, style]}>
      {Children.map(
        children,
        (child) => (
          <View style={{ width: dimensions.width, height: dimensions.height }}>
            {child}
          </View>
        ),
      )}
    </ScrollView>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
  },
});

const IslandSwitcher = registerComponent("IslandSwitcher", IslandSwitcherBase);

export { IslandSwitcher };
