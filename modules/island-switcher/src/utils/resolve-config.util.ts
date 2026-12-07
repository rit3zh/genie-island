import { ISLAND_SWITCHER_DEFAULT_CONFIG } from "../constants/island-switcher.const";
import type {
  TIslandSwitcherConfig,
  TIslandSwitcherResolvedConfig,
} from "../interface";

const resolveConfig = <T extends TIslandSwitcherConfig>(
  config: T,
): TIslandSwitcherResolvedConfig => ({
  carousel: { ...ISLAND_SWITCHER_DEFAULT_CONFIG.carousel, ...config.carousel },
  stack: { ...ISLAND_SWITCHER_DEFAULT_CONFIG.stack, ...config.stack },
  motion: { ...ISLAND_SWITCHER_DEFAULT_CONFIG.motion, ...config.motion },
  genie: { ...ISLAND_SWITCHER_DEFAULT_CONFIG.genie, ...config.genie },
  emerge: { ...ISLAND_SWITCHER_DEFAULT_CONFIG.emerge, ...config.emerge },
});

export { resolveConfig };
