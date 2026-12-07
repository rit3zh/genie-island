import { NOTES_ENTRIES } from "@/constants/components/app-preview.const";
import { registerComponent } from "@/utils/register-component.util";
import { SymbolView } from "expo-symbols";
import type { FC } from "react";
import { StyleSheet, Text, View } from "react-native";
import type { IPreviewSection } from "./interface";

const NotesBodyBase: FC<IPreviewSection> = ({ foreground }) => (
  <View style={styles.container}>
    <View style={styles.list}>
      {NOTES_ENTRIES.map((note, index) => (
        <View
          key={note.title}
          style={[
            styles.row,
            index > 0 && {
              borderTopColor: `${foreground}1A`,
              borderTopWidth: StyleSheet.hairlineWidth,
            },
          ]}
        >
          <Text style={[styles.title, { color: foreground }]}>
            {note.title}
          </Text>
          <Text
            style={[styles.preview, { color: foreground }]}
            numberOfLines={1}
          >
            <Text style={styles.date}>{note.date} </Text>
            {note.preview}
          </Text>
        </View>
      ))}
    </View>
    <View style={styles.footer}>
      <SymbolView name="square.and.pencil" size={28} tintColor="#E0A100" />
    </View>
  </View>
);

const styles = StyleSheet.create({
  container: {
    flex: 1,
    justifyContent: "space-between",
  },
  list: {
    borderRadius: 22,
    borderCurve: "continuous",
    backgroundColor: "rgba(255, 255, 255, 0.7)",
    paddingHorizontal: 18,
  },
  row: {
    paddingVertical: 16,
    gap: 4,
  },
  title: {
    fontSize: 18,
    fontWeight: "700",
  },
  preview: {
    fontSize: 15,
    opacity: 0.65,
  },
  date: {
    fontWeight: "600",
  },
  footer: {
    alignItems: "flex-end",
  },
});

const NotesBody = registerComponent("NotesBody", NotesBodyBase);

export { NotesBody };
