import { GradientFill } from "@/components/ui/gradient-fill";
import {
  TUNES_ARTWORK_GRADIENT,
  TUNES_ELAPSED,
  TUNES_PROGRESS,
  TUNES_REMAINING,
  TUNES_TRACK_ARTIST,
  TUNES_TRACK_TITLE,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const TunesBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    <View style={styles.artwork}>
      <GradientFill colors={TUNES_ARTWORK_GRADIENT} />
      <SymbolView
        name="music.note"
        size={96}
        tintColor="rgba(255, 255, 255, 0.92)"
        weight="bold"
      />
    </View>
    <View style={styles.meta}>
      <Text style={[styles.track, { color: foreground }]}>
        {TUNES_TRACK_TITLE}
      </Text>
      <Text style={[styles.artist, { color: foreground }]}>
        {TUNES_TRACK_ARTIST}
      </Text>
    </View>
    <View style={styles.progress}>
      <View
        style={[styles.progressTrack, { backgroundColor: `${foreground}33` }]}
      >
        <View
          style={[
            styles.fill,
            { backgroundColor: foreground, width: `${TUNES_PROGRESS * 100}%` },
          ]}
        />
      </View>
      <View style={styles.times}>
        <Text style={[styles.time, { color: foreground }]}>
          {TUNES_ELAPSED}
        </Text>
        <Text style={[styles.time, { color: foreground }]}>
          {TUNES_REMAINING}
        </Text>
      </View>
    </View>
    <View style={styles.controls}>
      <SymbolView name="backward.fill" size={34} tintColor={foreground} />
      <SymbolView name="pause.fill" size={52} tintColor={foreground} />
      <SymbolView name="forward.fill" size={34} tintColor={foreground} />
    </View>
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    gap: 26,
  },
  artwork: {
    aspectRatio: 1,
    width: "100%",
    borderRadius: 28,
    borderCurve: "continuous",
    overflow: "hidden",
    alignItems: "center",
    justifyContent: "center",
  },
  meta: {
    gap: 4,
  },
  track: {
    fontSize: 26,
    fontWeight: "700",
    letterSpacing: -0.4,
  },
  artist: {
    fontSize: 18,
    fontWeight: "500",
    opacity: 0.7,
  },
  progress: {
    gap: 8,
  },
  progressTrack: {
    height: 6,
    borderRadius: 3,
    overflow: "hidden",
  },
  fill: {
    height: "100%",
    borderRadius: 3,
  },
  times: {
    flexDirection: "row",
    justifyContent: "space-between",
  },
  time: {
    fontSize: 13,
    fontWeight: "600",
    opacity: 0.6,
    fontVariant: ["tabular-nums"],
  },
  controls: {
    flexDirection: "row",
    alignItems: "center",
    justifyContent: "space-evenly",
  },
});

const TunesBody = registerComponent("TunesBody", TunesBodyBase);

export { TunesBody };
