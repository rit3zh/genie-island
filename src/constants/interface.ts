import type { SymbolViewProps } from "expo-symbols";

type TSymbolName = Extract<SymbolViewProps["name"], string>;
type TAppVariant =
  | "tunes"
  | "forecast"
  | "notes"
  | "pulse"
  | "ledger"
  | "atlas";
type TGradient = readonly [string, string];
type TAppDefinition = {
  id: string;
  name: string;
  subtitle: string;
  symbol: TSymbolName;
  variant: TAppVariant;
  gradient: TGradient;
  foreground: string;
};

type THourlyForecast = {
  time: string;
  symbol: TSymbolName;
  temperature: string;
};

type TNoteEntry = {
  title: string;
  preview: string;
  date: string;
};

type TActivityRing = {
  label: string;
  value: string;
  progress: number;
  color: string;
  track: string;
};

type TTransaction = {
  title: string;
  detail: string;
  amount: string;
  symbol: TSymbolName;
};

type TPhotoCard = {
  id: string;
  source: number;
};

type TPalette = {
  background: string;
  backgroundDeep: string;
  text: string;
  textMuted: string;
  surface: string;
  surfaceBorder: string;
  textDarkMuted: string;
  glassTint: string;
};

export {
  type TActivityRing,
  type TAppDefinition,
  type TAppVariant,
  type TGradient,
  type THourlyForecast,
  type TNoteEntry,
  type TPalette,
  type TPhotoCard,
  type TSymbolName,
  type TTransaction,
};
