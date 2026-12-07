import type { TGradient } from "@/constants/interface";
import type { StyleProp, ViewStyle } from "react-native";

interface IGradientFill {
  colors: TGradient;
  angle?: "diagonal" | "vertical";
  style?: StyleProp<ViewStyle>;
}

export { type IGradientFill };
