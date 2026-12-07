import {
  ATLAS_DESTINATION,
  ATLAS_ETA,
  ATLAS_ROAD_COLOR,
  ATLAS_ROUTE_COLOR,
  ATLAS_WATER_COLOR,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const AtlasBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    <View style={styles.map}>
      <View style={[styles.water, { backgroundColor: ATLAS_WATER_COLOR }]} />
      <View style={[styles.road, styles.roadNorth]} />
      <View style={[styles.road, styles.roadMid]} />
      <View style={[styles.road, styles.roadWest]} />
      <View style={[styles.road, styles.roadEast]} />
      <View style={[styles.route, styles.routeLegA]} />
      <View style={[styles.route, styles.routeLegB]} />
      <View style={[styles.route, styles.routeLegC]} />
      <View style={styles.pin}>
        <SymbolView name="mappin.circle.fill" size={44} tintColor="#FF3B30" />
      </View>
    </View>
    <View style={styles.sheet}>
      <SymbolView
        name="location.fill"
        size={22}
        tintColor={ATLAS_ROUTE_COLOR}
      />
      <View style={styles.sheetText}>
        <Text style={[styles.destination, { color: foreground }]}>
          {ATLAS_DESTINATION}
        </Text>
        <Text style={[styles.eta, { color: foreground }]}>{ATLAS_ETA}</Text>
      </View>
    </View>
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    gap: 18,
  },
  map: {
    flex: 1,
    borderRadius: 28,
    borderCurve: "continuous",
    overflow: "hidden",
    backgroundColor: "#E8F5E9",
  },
  water: {
    position: "absolute",
    left: "-20%",
    right: "-20%",
    top: "72%",
    bottom: "-20%",
    borderTopLeftRadius: 400,
    borderTopRightRadius: 260,
  },
  road: {
    position: "absolute",
    backgroundColor: ATLAS_ROAD_COLOR,
  },
  roadNorth: {
    left: "-10%",
    right: "-10%",
    top: "27%",
    height: 14,
    transform: [{ rotate: "10deg" }],
  },
  roadMid: {
    left: "-10%",
    right: "-10%",
    top: "50%",
    height: 10,
    transform: [{ rotate: "-4deg" }],
  },
  roadWest: {
    top: "-10%",
    bottom: "-10%",
    left: "27%",
    width: 12,
    transform: [{ rotate: "-7deg" }],
  },
  roadEast: {
    top: "-5%",
    height: "80%",
    left: "64%",
    width: 10,
    transform: [{ rotate: "5deg" }],
  },
  route: {
    position: "absolute",
    backgroundColor: ATLAS_ROUTE_COLOR,
    borderRadius: 4,
  },
  routeLegA: {
    left: "31%",
    top: "15%",
    height: "35%",
    width: 7,
  },
  routeLegB: {
    left: "31%",
    width: "32%",
    top: "49%",
    height: 7,
  },
  routeLegC: {
    left: "62%",
    top: "49%",
    height: "19%",
    width: 7,
  },
  pin: {
    position: "absolute",
    left: "58%",
    top: "62%",
  },
  sheet: {
    flexDirection: "row",
    alignItems: "center",
    gap: 14,
    padding: 18,
    borderRadius: 22,
    borderCurve: "continuous",
    backgroundColor: "rgba(255, 255, 255, 0.75)",
  },
  sheetText: {
    gap: 2,
  },
  destination: {
    fontSize: 19,
    fontWeight: "700",
  },
  eta: {
    fontSize: 15,
    opacity: 0.65,
  },
});

const AtlasBody = registerComponent("AtlasBody", AtlasBodyBase);

export { AtlasBody };
