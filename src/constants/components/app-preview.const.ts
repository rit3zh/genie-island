import type {
  TActivityRing,
  TAppDefinition,
  TGradient,
  THourlyForecast,
  TNoteEntry,
  TTransaction,
} from "../interface";

const APP_PREVIEW_APPS: readonly TAppDefinition[] = [
  {
    id: "tunes",
    name: "Tunes",
    subtitle: "Now Playing",
    symbol: "music.note",
    variant: "tunes",
    gradient: ["#FF5F6D", "#5B247A"],
    foreground: "#FFFFFF",
  },
  {
    id: "forecast",
    name: "Forecast",
    subtitle: "Lisbon",
    symbol: "cloud.sun.fill",
    variant: "forecast",
    gradient: ["#4FACFE", "#1E3C72"],
    foreground: "#FFFFFF",
  },
  {
    id: "notes",
    name: "Notes",
    subtitle: "4 notes",
    symbol: "note.text",
    variant: "notes",
    gradient: ["#FFF9E6", "#FFE9A8"],
    foreground: "#2B2306",
  },
  {
    id: "pulse",
    name: "Pulse",
    subtitle: "Today",
    symbol: "bolt.heart.fill",
    variant: "pulse",
    gradient: ["#1A1A1A", "#000000"],
    foreground: "#FFFFFF",
  },
  {
    id: "ledger",
    name: "Ledger",
    subtitle: "Balance",
    symbol: "creditcard.fill",
    variant: "ledger",
    gradient: ["#232946", "#0E1024"],
    foreground: "#FFFFFF",
  },
  {
    id: "atlas",
    name: "Atlas",
    subtitle: "Exploring nearby",
    symbol: "map.fill",
    variant: "atlas",
    gradient: ["#D7F5DD", "#A8E0B7"],
    foreground: "#0F2E1A",
  },
];

const APP_PREVIEW_ICON_SIZE: number = 52;
const APP_PREVIEW_ICON_RADIUS: number = 14;
const APP_PREVIEW_HORIZONTAL_PADDING: number = 24;
const APP_PREVIEW_TOP_SPACING: number = 18;

const TUNES_ARTWORK_GRADIENT: TGradient = ["#FFC371", "#FF5F6D"];
const TUNES_TRACK_TITLE: string = "Midnight Drive";
const TUNES_TRACK_ARTIST: string = "Neon Coast";
const TUNES_PROGRESS: number = 0.42;
const TUNES_ELAPSED: string = "1:42";
const TUNES_REMAINING: string = "-2:21";

const FORECAST_TEMPERATURE: string = "21°";
const FORECAST_CONDITION: string = "Mostly Sunny";
const FORECAST_RANGE: string = "H:24°  L:15°";
const FORECAST_HOURLY: readonly THourlyForecast[] = [
  { time: "Now", symbol: "sun.max.fill", temperature: "21°" },
  { time: "14", symbol: "sun.max.fill", temperature: "23°" },
  { time: "15", symbol: "cloud.sun.fill", temperature: "24°" },
  { time: "16", symbol: "cloud.sun.fill", temperature: "22°" },
  { time: "17", symbol: "cloud.rain.fill", temperature: "19°" },
  { time: "18", symbol: "moon.stars.fill", temperature: "17°" },
];

const NOTES_ENTRIES: readonly TNoteEntry[] = [
  { title: "Island morph ideas", preview: "Squeeze, dissolve, then let the island gulp it.", date: "09:41" },
  { title: "Groceries", preview: "Oat milk, lemons, sourdough, basil", date: "Yesterday" },
  { title: "Trip to Porto", preview: "Train at 08:15 · Ribeira walk · Francesinha", date: "Mon" },
  { title: "Reading list", preview: "Designing Interfaces, The Shape of Design", date: "Sun" },
];

const PULSE_RINGS: readonly TActivityRing[] = [
  { label: "Move", value: "420/600 kcal", progress: 0.7, color: "#FA114F", track: "rgba(250, 17, 79, 0.22)" },
  { label: "Exercise", value: "24/30 min", progress: 0.8, color: "#A6FF00", track: "rgba(166, 255, 0, 0.2)" },
  { label: "Stand", value: "9/12 hrs", progress: 0.75, color: "#00F0FF", track: "rgba(0, 240, 255, 0.2)" },
];

const LEDGER_BALANCE: string = "$4,281.50";
const LEDGER_CARD_GRADIENT: TGradient = ["#7F5AF0", "#2CB67D"];
const LEDGER_CARD_NUMBER: string = "••••  ••••  ••••  4821";
const LEDGER_TRANSACTIONS: readonly TTransaction[] = [
  { title: "Corner Café", detail: "Today, 08:12", amount: "-$4.80", symbol: "cup.and.saucer.fill" },
  { title: "Metro Pass", detail: "Yesterday", amount: "-$32.00", symbol: "tram.fill" },
  { title: "Market Hall", detail: "Mon", amount: "-$56.20", symbol: "cart.fill" },
];

const ATLAS_DESTINATION: string = "Ferry Terminal";
const ATLAS_ETA: string = "12 min · 2.4 km";
const ATLAS_ROAD_COLOR: string = "rgba(255, 255, 255, 0.85)";
const ATLAS_WATER_COLOR: string = "#8FD3F4";
const ATLAS_ROUTE_COLOR: string = "#007AFF";

export {
  APP_PREVIEW_APPS,
  APP_PREVIEW_HORIZONTAL_PADDING,
  APP_PREVIEW_ICON_RADIUS,
  APP_PREVIEW_ICON_SIZE,
  APP_PREVIEW_TOP_SPACING,
  ATLAS_DESTINATION,
  ATLAS_ETA,
  ATLAS_ROAD_COLOR,
  ATLAS_ROUTE_COLOR,
  ATLAS_WATER_COLOR,
  FORECAST_CONDITION,
  FORECAST_HOURLY,
  FORECAST_RANGE,
  FORECAST_TEMPERATURE,
  LEDGER_BALANCE,
  LEDGER_CARD_GRADIENT,
  LEDGER_CARD_NUMBER,
  LEDGER_TRANSACTIONS,
  NOTES_ENTRIES,
  PULSE_RINGS,
  TUNES_ARTWORK_GRADIENT,
  TUNES_ELAPSED,
  TUNES_PROGRESS,
  TUNES_REMAINING,
  TUNES_TRACK_ARTIST,
  TUNES_TRACK_TITLE,
};
