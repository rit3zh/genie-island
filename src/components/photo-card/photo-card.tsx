import { registerComponent } from "@/utils/register-component.util";
import { Image } from "expo-image";
import type { FC } from "react";
import { StyleSheet, View } from "react-native";
import type { IPhotoCard } from "./interface";

const PhotoCardBase: FC<IPhotoCard> = ({ photo }) => (
  <View style={styles.container}>
    <Image
      source={photo.source}
      contentFit="cover"
      style={StyleSheet.absoluteFill}
    />
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    overflow: "hidden",
  },
});

const PhotoCard = registerComponent("PhotoCard", PhotoCardBase);

export { PhotoCard };
