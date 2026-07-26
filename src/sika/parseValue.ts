// Lightweight value parsers for guided voice steps.
// Handles digits, English number words, and common Twi numbers.

const EN_NUMS: Record<string, number> = {
  zero: 0, one: 1, two: 2, three: 3, four: 4, five: 5, six: 6, seven: 7,
  eight: 8, nine: 9, ten: 10, eleven: 11, twelve: 12, thirteen: 13,
  fourteen: 14, fifteen: 15, sixteen: 16, seventeen: 17, eighteen: 18,
  nineteen: 19, twenty: 20, thirty: 30, forty: 40, fifty: 50, sixty: 60,
  seventy: 70, eighty: 80, ninety: 90, hundred: 100, thousand: 1000,
};

const TW_NUMS: Record<string, number> = {
  hwee: 0, baako: 1, mmienu: 2, "mmiɛnsa": 3, mmiensa: 3, nnan: 4, "ɛnan": 4,
  nnum: 5, nsia: 6, nson: 7, nwɔtwe: 8, nwotwe: 8, nkron: 9, du: 10,
  dubaako: 11, dummienu: 12, aduonu: 20, aduasa: 30, aduanan: 40, aduonum: 50,
  aduosia: 60, aduɔson: 70, aduoson: 70, aduowɔtwe: 80, aduowotwe: 80,
  aduokron: 90, ɔha: 100, oha: 100, apem: 1000,
};

/** Extract the first sensible positive number from a free-form transcript. */
export function parseNumber(text: string): number | null {
  const cleaned = text.toLowerCase().trim();
  if (!cleaned) return null;

  // Direct digit (allows decimals like 2.5)
  const digit = cleaned.match(/-?\d+(?:\.\d+)?/);
  if (digit) {
    const n = Number(digit[0]);
    if (Number.isFinite(n)) return n;
  }

  // Word-based: sum simple compounds e.g. "twenty five" => 25, "aduonu nnum" => 25
  const tokens = cleaned.split(/[\s,-]+/).filter(Boolean);
  let total = 0;
  let current = 0;
  let matched = false;
  for (const t of tokens) {
    const en = EN_NUMS[t];
    const tw = TW_NUMS[t];
    const v = en ?? tw;
    if (v == null) continue;
    matched = true;
    if (v === 100 || v === 1000) {
      current = (current || 1) * v;
      total += current;
      current = 0;
    } else {
      current += v;
    }
  }
  if (matched) return total + current;
  return null;
}

/** Best-effort cleanup for an item / description string. */
export function parseLabel(text: string): string {
  return text
    .trim()
    .replace(/[.,;!?]+$/g, "")
    .replace(/\s+/g, " ");
}

/** Fuzzy-match a spoken phrase against inventory item names. */
export function matchInventoryName<T extends { id: string; name: string }>(
  text: string,
  items: T[],
): T | null {
  const q = text.toLowerCase().trim();
  if (!q || items.length === 0) return null;
  // Exact / substring first
  const exact = items.find((i) => i.name.toLowerCase() === q);
  if (exact) return exact;
  const sub = items.find(
    (i) => q.includes(i.name.toLowerCase()) || i.name.toLowerCase().includes(q),
  );
  if (sub) return sub;
  // Token overlap
  const qTokens = new Set(q.split(/\s+/));
  let best: { item: T; score: number } | null = null;
  for (const i of items) {
    const tokens = i.name.toLowerCase().split(/\s+/);
    const overlap = tokens.filter((t) => qTokens.has(t)).length;
    if (overlap > 0 && (!best || overlap > best.score)) best = { item: i, score: overlap };
  }
  return best?.item ?? null;
}
