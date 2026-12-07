import {
  APP_PREVIEW_ICON_RADIUS,
  APP_PREVIEW_ICON_SIZE,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IAppPreview } from "./interface";

const PreviewHeaderBase: FC<IAppPreview> = ({ app }) => (
  <View style={styles.row}>
    <View style={[styles.icon, { backgroundColor: `${app.foreground}1F` }]}>
      <SymbolView
        name={app.symbol}
        size={26}
        tintColor={app.foreground}
        weight="semibold"
      />
    </View>
    <View style={styles.titles}>
      <Text style={[styles.title, { color: app.foreground }]}>{app.name}</Text>
      <Text style={[styles.subtitle, { color: app.foreground }]}>
        {app.subtitle}
      </Text>
    </View>
  </View>
);

const styles = StyleSheet.create({
  row: {
    flexDirection: "row",
    alignItems: "center",
    gap: 14,
  },
  icon: {
    width: APP_PREVIEW_ICON_SIZE,
    height: APP_PREVIEW_ICON_SIZE,
    borderRadius: APP_PREVIEW_ICON_RADIUS,
    borderCurve: "continuous",
    alignItems: "center",
    justifyContent: "center",
  },
  titles: {
    gap: 2,
  },
  title: {
    fontSize: 30,
    fontWeight: "800",
    letterSpacing: -0.6,
  },
  subtitle: {
    fontSize: 15,
    fontWeight: "500",
    opacity: 0.7,
  },
});

const PreviewHeader = registerComponent("PreviewHeader", PreviewHeaderBase);

export { PreviewHeader };
