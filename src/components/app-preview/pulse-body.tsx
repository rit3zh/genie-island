import { PULSE_RINGS } from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const PulseBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    {PULSE_RINGS.map((ring) => (
      <View key={ring.label} style={styles.stat}>
        <View style={styles.row}>
          <Text style={[styles.label, { color: foreground }]}>
            {ring.label}
          </Text>
          <Text style={[styles.value, { color: ring.color }]}>
            {ring.value}
          </Text>
        </View>
        <View style={[styles.track, { backgroundColor: ring.track }]}>
          <View
            style={[
              styles.fill,
              { backgroundColor: ring.color, width: `${ring.progress * 100}%` },
            ]}
          />
        </View>
      </View>
    ))}
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    gap: 28,
    marginTop: 16,
  },
  stat: {
    gap: 10,
  },
  row: {
    flexDirection: "row",
    alignItems: "baseline",
    justifyContent: "space-between",
  },
  label: {
    fontSize: 17,
    fontWeight: "600",
  },
  value: {
    fontSize: 24,
    fontWeight: "700",
    fontVariant: ["tabular-nums"],
    letterSpacing: -0.5,
  },
  track: {
    height: 14,
    borderRadius: 7,
    overflow: "hidden",
  },
  fill: {
    height: "100%",
    borderRadius: 7,
  },
});

const PulseBody = registerComponent("PulseBody", PulseBodyBase);

export { PulseBody };
