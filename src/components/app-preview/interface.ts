import type { TAppDefinition } from "@/constants/interface";

interface IAppPreview {
  app: TAppDefinition;
}

interface IPreviewSection {
  foreground: string;
}

export { type IAppPreview, type IPreviewSection };
