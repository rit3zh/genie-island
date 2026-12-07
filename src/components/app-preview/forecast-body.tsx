import {
  FORECAST_CONDITION,
  FORECAST_HOURLY,
  FORECAST_RANGE,
  FORECAST_TEMPERATURE,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const ForecastBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    <View style={styles.hero}>
      <Text style={[styles.temperature, { color: foreground }]}>
        {FORECAST_TEMPERATURE}
      </Text>
      <Text style={[styles.condition, { color: foreground }]}>
        {FORECAST_CONDITION}
      </Text>
      <Text style={[styles.range, { color: foreground }]}>
        {FORECAST_RANGE}
      </Text>
    </View>
    <View style={styles.panel}>
      {FORECAST_HOURLY.map((hour) => (
        <View key={hour.time} style={styles.hour}>
          <Text style={[styles.hourLabel, { color: foreground }]}>
            {hour.time}
          </Text>
          <SymbolView
            name={hour.symbol}
            size={24}
            type="multicolor"
            tintColor={foreground}
          />
          <Text style={[styles.hourValue, { color: foreground }]}>
            {hour.temperature}
          </Text>
        </View>
      ))}
    </View>
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    gap: 36,
  },
  hero: {
    alignItems: "center",
    marginTop: 24,
  },
  temperature: {
    fontSize: 112,
    fontWeight: "200",
    letterSpacing: -4,
  },
  condition: {
    fontSize: 22,
    fontWeight: "600",
  },
  range: {
    fontSize: 17,
    fontWeight: "500",
    opacity: 0.75,
    marginTop: 4,
  },
  panel: {
    flexDirection: "row",
    justifyContent: "space-between",
    padding: 18,
    borderRadius: 24,
    borderCurve: "continuous",
    backgroundColor: "rgba(255, 255, 255, 0.16)",
  },
  hour: {
    alignItems: "center",
    gap: 10,
  },
  hourLabel: {
    fontSize: 14,
    fontWeight: "600",
  },
  hourValue: {
    fontSize: 17,
    fontWeight: "600",
  },
});

const ForecastBody = registerComponent("ForecastBody", ForecastBodyBase);

export { ForecastBody };
