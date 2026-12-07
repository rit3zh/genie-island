import { GradientFill } from "@/components/ui/gradient-fill";
import {
  LEDGER_BALANCE,
  LEDGER_CARD_GRADIENT,
  LEDGER_CARD_NUMBER,
  LEDGER_TRANSACTIONS,
} from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const LedgerBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    <Text style={[styles.balance, { color: foreground }]}>
      {LEDGER_BALANCE}
    </Text>
    <View style={styles.card}>
      <GradientFill colors={LEDGER_CARD_GRADIENT} />
      <SymbolView
        name="wave.3.right"
        size={26}
        tintColor="rgba(255, 255, 255, 0.9)"
      />
      <Text style={styles.cardNumber}>{LEDGER_CARD_NUMBER}</Text>
    </View>
    <View style={styles.list}>
      {LEDGER_TRANSACTIONS.map((transaction) => (
        <View key={transaction.title} style={styles.row}>
          <View style={styles.badge}>
            <SymbolView
              name={transaction.symbol}
              size={20}
              tintColor={foreground}
            />
          </View>
          <View style={styles.rowText}>
            <Text style={[styles.rowTitle, { color: foreground }]}>
              {transaction.title}
            </Text>
            <Text style={[styles.rowDetail, { color: foreground }]}>
              {transaction.detail}
            </Text>
          </View>
          <Text style={[styles.amount, { color: foreground }]}>
            {transaction.amount}
          </Text>
        </View>
      ))}
    </View>
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    gap: 24,
  },
  balance: {
    fontSize: 44,
    fontWeight: "700",
    letterSpacing: -1.2,
    fontVariant: ["tabular-nums"],
  },
  card: {
    aspectRatio: 1.586,
    borderRadius: 24,
    borderCurve: "continuous",
    overflow: "hidden",
    padding: 22,
    justifyContent: "space-between",
    alignItems: "flex-end",
  },
  cardNumber: {
    alignSelf: "flex-start",
    color: "#FFFFFF",
    fontSize: 19,
    fontWeight: "600",
    letterSpacing: 1,
  },
  list: {
    gap: 16,
  },
  row: {
    flexDirection: "row",
    alignItems: "center",
    gap: 14,
  },
  badge: {
    width: 42,
    height: 42,
    borderRadius: 21,
    backgroundColor: "rgba(255, 255, 255, 0.12)",
    alignItems: "center",
    justifyContent: "center",
  },
  rowText: {
    flex: 1,
    gap: 2,
  },
  rowTitle: {
    fontSize: 17,
    fontWeight: "600",
  },
  rowDetail: {
    fontSize: 14,
    opacity: 0.6,
  },
  amount: {
    fontSize: 17,
    fontWeight: "600",
    fontVariant: ["tabular-nums"],
  },
});

const LedgerBody = registerComponent("LedgerBody", LedgerBodyBase);

export { LedgerBody };
