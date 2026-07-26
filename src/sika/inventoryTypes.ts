export type InventoryItem = {
  id: string;
  name: string;
  unit: string; // e.g. pcs, bags, crates
  costPerUnit?: number; // GHS
  createdAt: string; // ISO
};

export type StockMove = {
  id: string;
  itemId: string;
  qtyDelta: number; // +in / -out
  createdAt: string; // ISO
};
