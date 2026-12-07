import type { TIslandSwitcherMode } from "@/modules/island-switcher";

const SWITCHER_HINT_MESSAGES: Record<TIslandSwitcherMode, string> = {
  carousel: "Swipe to browse · Tap to open the switcher",
  stack: "Swipe a card up into the island · Tap to focus",
};

const SWITCHER_HINT_EMPTY_TITLE: string = "All clear";
const SWITCHER_HINT_EMPTY_SUBTITLE: string = "Your cards are tucked into the island.";
const SWITCHER_HINT_RESTORE_LABEL: string = "Bring them back";
const SWITCHER_HINT_FADE_MS: number = 260;

export {
  SWITCHER_HINT_EMPTY_SUBTITLE,
  SWITCHER_HINT_EMPTY_TITLE,
  SWITCHER_HINT_FADE_MS,
  SWITCHER_HINT_MESSAGES,
  SWITCHER_HINT_RESTORE_LABEL,
};
