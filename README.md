# genie-island

An app switcher for iOS that pours out of the Dynamic Island, with Metal genie and ripple shaders that swallow cards back when dismiss

---

https://github.com/user-attachments/assets/c967db19-ed3d-4d8a-8aac-f8297afcdbb3

## ⚙️ Installation

```bash
git clone https://github.com/rit3zh/genie-island
cd genie-island
bun install
bunx expo run:ios
```

This uses a local native module ([`modules/island-switcher`](modules/island-switcher)), so it needs a development build and won't run in Expo Go. The switcher is iOS only and looks best on a device with a Dynamic Island. On web it falls back to a plain paging scroll view.

---

## 🚀 Usage

Wrap any children in `IslandSwitcher`. Each child becomes a card:

```tsx
import { useState } from "react";
import { StyleSheet } from "react-native";
import {
  IslandSwitcher,
  type TIslandSwitcherMode,
} from "@/modules/island-switcher";

export default function Screen() {
  const [mode, setMode] = useState<TIslandSwitcherMode>("carousel");

  return (
    <IslandSwitcher
      mode={mode}
      onModeChange={setMode}
      onIndexChange={(index) => {}}
      onDismiss={(index) => {}}
      style={StyleSheet.absoluteFill}
    >
      <CardOne />
      <CardTwo />
      <CardThree />
    </IslandSwitcher>
  );
}
```

Tap a card to switch between `carousel` and `stack`. In stack mode, swipe a card up and the island gulps it down.

You can also dismiss a card from code with a ref:

```tsx
const switcher = useRef<IIslandSwitcherRef>(null);

await switcher.current?.dismiss(0);
```

| Prop             | Type                     | Default      |
| ---------------- | ------------------------ | ------------ |
| `mode`           | `"carousel" \| "stack"`  | `"carousel"` |
| `dismissEnabled` | `boolean`                | `true`       |
| `hapticsEnabled` | `boolean`                | `true`       |
| `labels`         | `TIslandSwitcherLabel[]` | `[]`         |
| `config`         | `TIslandSwitcherConfig`  | defaults     |
| `onModeChange`   | `(mode) => void`         |              |
| `onIndexChange`  | `(index) => void`        |              |
| `onDismiss`      | `(index) => void`        |              |

---

## 🧩 Customizing

Every part of the motion can be tuned through `config`. Pass only the values you want to change; the rest fall back to `ISLAND_SWITCHER_DEFAULT_CONFIG`.

| What                                   | Where                                                                                                                            |
| -------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- |
| Cards (images)                         | `PHOTO_CARDS` in [`src/constants/components/photo-card.const.ts`](src/constants/components/photo-card.const.ts)                  |
| Carousel and stack layout              | `carousel` / `stack` in [`src/constants/components/island-switcher.const.ts`](src/constants/components/island-switcher.const.ts) |
| Springs, scrolling and dismiss physics | `motion` in [`src/constants/components/island-switcher.const.ts`](src/constants/components/island-switcher.const.ts)             |
| Genie funnel, goo and blur             | `genie` in [`src/constants/components/island-switcher.const.ts`](src/constants/components/island-switcher.const.ts)              |
| Emerge wobble, glow and ripple         | `emerge` in [`src/constants/components/island-switcher.const.ts`](src/constants/components/island-switcher.const.ts)             |
| All config options                     | [`modules/island-switcher/src/interface.ts`](modules/island-switcher/src/interface.ts)                                           |
| Shaders                                | [`modules/island-switcher/ios/Shaders`](modules/island-switcher/ios/Shaders)                                                     |
| Wallpaper                              | [`src/constants/components/wallpaper.const.ts`](src/constants/components/wallpaper.const.ts)                                     |
| Colours                                | [`src/constants/palette.const.ts`](src/constants/palette.const.ts)                                                               |

---

## 💡 Inspiration

Inspired by [this post](https://x.com/marmobs/status/2102028620931756379) from [@marmobs](https://x.com/marmobs).

---

## 🧱 Stack

[Expo SDK 58](https://expo.dev/changelog) · [React Native 0.88](https://reactnative.dev/) · [Expo Router](https://docs.expo.dev/router/introduction/) · [Expo Modules](https://docs.expo.dev/modules/overview/) · [Metal](https://developer.apple.com/metal/) · [Reanimated](https://docs.swmansion.com/react-native-reanimated/)
