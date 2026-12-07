import type { TIslandSwitcherMode } from "@/modules/island-switcher";

interface ISwitcherHint {
  mode: TIslandSwitcherMode;
  isEmpty: boolean;
  onRestore: () => void;
}

export { type ISwitcherHint };
