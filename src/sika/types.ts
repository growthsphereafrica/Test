export type TransactionType = "sale" | "cost";

export type TxCategory =
  | "Food"        // Aduane
  | "Logistics"   // Akwantu
  | "Rent"        // Rent
  | "Utilities"   // Nneɛma
  | "Inventory"   // Agyapadeɛ
  | "Other";

export type Transaction = {
  id: string;
  type: TransactionType;
  amount: number;
  description: string;
  category: TxCategory;
  createdAt: string; // ISO
  source?: "voice" | "manual";
  rawText?: string;
};
