import { registerComponent } from "@/utils/register-component.util";
import type { FC } from "react";
import { StyleSheet, View } from "react-native";

const WallpaperBase: FC = () => (
  <View
    pointerEvents="none"
    style={[
      StyleSheet.absoluteFill,
      {
        backgroundColor: "#fff",
      },
    ]}
  >
    {/* <Image
      source={WALLPAPER_SOURCE}
      contentFit="cover"
      blurRadius={100}
      style={StyleSheet.absoluteFill}
    /> */}
  </View>
);

const Wallpaper = registerComponent("Wallpaper", WallpaperBase);

export { Wallpaper };
