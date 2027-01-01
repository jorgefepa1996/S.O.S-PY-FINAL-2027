export function upsertById<T extends { id: string }>(items: readonly T[], item: T): T[] {
  const existingIndex = items.findIndex(current => current.id === item.id);
  if (existingIndex === -1) return [...items, item];

  const next = [...items];
  next[existingIndex] = item;
  return next;
}
