const removeAt = <TItem>(items: readonly TItem[], index: number): readonly TItem[] =>
  items.filter((_item, position) => position !== index);

export { removeAt };
