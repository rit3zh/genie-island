import { useState, type FC } from "react";
import { StyleSheet, View } from "react-native";

import { PhotoCard } from "@/components/photo-card";
import { SwitcherHint } from "@/components/switcher-hint";
import { Wallpaper } from "@/components/wallpaper";
import { ISLAND_SWITCHER_CONFIG } from "@/constants/components/island-switcher.const";
import { PHOTO_CARDS } from "@/constants/components/photo-card.const";
import type { TPhotoCard } from "@/constants/interface";
import { PALETTE } from "@/constants/palette.const";
import {
  IslandSwitcher,
  type TIslandSwitcherMode,
} from "@/modules/island-switcher";
import { removeAt } from "@/utils/remove-at.util";

const Index: FC = () => {
  const [photos, setPhotos] = useState<readonly TPhotoCard[]>(PHOTO_CARDS);
  const [mode, setMode] = useState<TIslandSwitcherMode>("carousel");
  return (
    <View style={styles.container}>
      <Wallpaper />
      <IslandSwitcher
        config={ISLAND_SWITCHER_CONFIG}
        mode={mode}
        onModeChange={setMode}
        onDismiss={(index) => setPhotos((current) => removeAt(current, index))}
        style={StyleSheet.absoluteFill}
      >
        {photos.map((photo) => (
          <PhotoCard key={photo.id} photo={photo} />
        ))}
      </IslandSwitcher>
      <SwitcherHint
        mode={mode}
        isEmpty={photos.length === 0}
        onRestore={() => setPhotos(PHOTO_CARDS)}
      />
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: PALETTE.background,
  },
});

export default Index;
