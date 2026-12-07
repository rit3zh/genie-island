import { registerComponent } from "@/utils/register-component.util";
import type { FC } from "react";
import { StyleSheet, View } from "react-native";
import type { IGradientFill } from "./interface";

const GradientFillBase: FC<IGradientFill> = ({
  colors,
  angle = "diagonal",
  style,
}) => (
  <View
    pointerEvents="none"
    style={[
      StyleSheet.absoluteFill,
      {
        backgroundImage: `linear-gradient(${angle === "diagonal" ? "135deg" : "180deg"}, ${colors[0]}, ${colors[1]})`,
      },
      style,
    ]}
  />
);

const GradientFill = registerComponent("GradientFill", GradientFillBase);

export { GradientFill };
