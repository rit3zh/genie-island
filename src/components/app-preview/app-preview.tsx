import { GradientFill } from "@/components/ui/gradient-fill";
import {
  APP_PREVIEW_HORIZONTAL_PADDING,
  APP_PREVIEW_TOP_SPACING,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import type { FC } from "react";
import { StyleSheet, View } from "react-native";
import { useSafeAreaInsets } from "react-native-safe-area-context";
import type { IAppPreview } from "./interface";
import { PreviewBody } from "./preview-body";
import { PreviewHeader } from "./preview-header";

const AppPreviewBase: FC<IAppPreview> = ({ app }: IAppPreview) => {
  const insets = useSafeAreaInsets();
  return (
    <View style={styles.container}>
      <GradientFill colors={app.gradient} />
      <View
        style={[
          styles.content,
          {
            paddingTop: insets.top + APP_PREVIEW_TOP_SPACING,
            paddingBottom: insets.bottom + APP_PREVIEW_TOP_SPACING,
          },
        ]}
      >
        <PreviewHeader app={app} />
        <PreviewBody app={app} />
      </View>
    </View>
  );
};

const styles = StyleSheet.create({
  container: {
    flex: 1,
    overflow: "hidden",
  },
  content: {
    flex: 1,
    paddingHorizontal: APP_PREVIEW_HORIZONTAL_PADDING,
    gap: 28,
  },
});

const AppPreview = registerComponent("AppPreview", AppPreviewBase);

export { AppPreview };
