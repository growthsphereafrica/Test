import type { TransactionType, TxCategory } from "@/sika/types";

function normalize(text: string) {
  return text
    .toLowerCase()
    .normalize("NFKD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/["\u201C\u201D]/g, '"')
    .replace(/['\u2019]/g, "'")
    .trim();
}

/** Map of English number words to values */
const EN_NUM: Record<string, number> = {
  zero: 0, one: 1, two: 2, three: 3, four: 4, five: 5, six: 6, seven: 7, eight: 8, nine: 9,
  ten: 10, eleven: 11, twelve: 12, thirteen: 13, fourteen: 14, fifteen: 15, sixteen: 16,
  seventeen: 17, eighteen: 18, nineteen: 19, twenty: 20, thirty: 30, forty: 40, fifty: 50,
  sixty: 60, seventy: 70, eighty: 80, ninety: 90, hundred: 100, thousand: 1000,
};

function extractEnglishNumberWords(text: string): number | null {
  const tokens = normalize(text).split(/\s+/);
  let total = 0;
  let current = 0;
  let found = false;

  for (const t of tokens) {
    if (t in EN_NUM) {
      found = true;
      const val = EN_NUM[t];
      if (val === 1000) {
        current = current === 0 ? 1000 : current * 1000;
        total += current;
        current = 0;
      } else if (val === 100) {
        current = current === 0 ? 100 : current * 100;
      } else {
        current += val;
      }
    }
  }
  total += current;
  return found ? total : null;
}

function extractFirstNumber(text: string): number | null {
  const m = text.match(/(\d{1,3}(?:,\d{3})+|\d+)(?:\.(\d+))?/);
  if (!m) return null;
  const intPart = (m[1] ?? "").replace(/,/g, "");
  const decPart = m[2];
  const n = Number(decPart ? `${intPart}.${decPart}` : intPart);
  return Number.isFinite(n) ? n : null;
}

const TW_NUM: Record<string, number> = {
  hwee: 0, baako: 1, mmienu: 2, mmenum: 2, mmiensa: 3,
  "\u025Bnan": 4, enan: 4, enum: 5, nsia: 6, nson: 7,
  nwotwe: 8, "nw\u0254twe": 8, nkron: 9, edu: 10, du: 10,
  aduonu: 20, aduasa: 30, aduanan: 40, aduonum: 50,
  aduosia: 60, aduonson: 70, aduonwotwe: 80, "aduonw\u0254twe": 80,
  "aduonkr\u0254n": 90, "\u0254ha": 100, oha: 100,
};

function extractTwiNumber(text: string): number | null {
  const tokens = normalize(text).split(/\s+/).filter(Boolean);
  const vals: number[] = [];
  for (const t of tokens) {
    if (t in TW_NUM) vals.push(TW_NUM[t]!);
  }
  if (!vals.length) return null;
  if (vals.length >= 2) {
    const tens = vals.find((v) => v >= 20 && v % 10 === 0 && v <= 90);
    const unit = vals.find((v) => v >= 1 && v <= 9);
    if (tens && unit) return tens + unit;
  }
  return vals[0] ?? null;
}

const CATEGORY_KEYWORDS: Array<{ category: TxCategory; words: string[] }> = [
  { category: "Food", words: ["aduane", "nnuane", "edwuma", "rice", "fufu", "banku", "soup", "meat", "fish", "water", "nsuo"] },
  { category: "Logistics", words: ["trotro", "tro tro", "taxi", "transport", "fuel", "petrol", "diesel", "fare", "k\u0254", "ko"] },
  { category: "Rent", words: ["rent", "house", "fie", "dan", "shop", "stall", "ofie"] },
  { category: "Utilities", words: ["light", "ecg", "electric", "dumsor", "water bill", "nsuo ho ka", "data", "airtime"] },
  { category: "Inventory", words: ["stock", "inventory", "goods", "nneema", "nne\u025Bma", "sika so nneema", "wholesale", "supplier"] },
];

function detectCategory(text: string): TxCategory {
  const t = normalize(text);
  for (const g of CATEGORY_KEYWORDS) {
    for (const w of g.words) {
      const ww = normalize(w);
      if (!ww) continue;
      if (t.includes(ww)) return g.category;
    }
  }
  return "Other";
}

export function parseTransactionFromText({
  text,
  type,
}: {
  text: string;
  type: TransactionType;
}): { amount: number; description: string; category: TxCategory; rawText: string } {
  const rawText = text.trim().slice(0, 500);
  const amount = extractFirstNumber(rawText) ?? extractEnglishNumberWords(rawText) ?? extractTwiNumber(rawText) ?? 0;
  const category: TxCategory = detectCategory(rawText);

  // Strip leading type keywords (sale/sold/cost/paid) and numbers from description
  const typeWords = /\b(sale|sales|sold|cost|costs|paid|bought|buy|expense)\b/gi;
  const numWords = /\b(zero|one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|thirteen|fourteen|fifteen|sixteen|seventeen|eighteen|nineteen|twenty|thirty|forty|fifty|sixty|seventy|eighty|ninety|hundred|thousand)\b/gi;
  const description = rawText
    .replace(typeWords, "")
    .replace(/(\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?/g, "")
    .replace(numWords, "")
    .replace(/\b(cedis?|ghana|ghc|ghs)\b/gi, "")
    .replace(/\s+/g, " ")
    .trim();

  return {
    amount: Math.max(0, Math.min(amount, 1_000_000)),
    description: description || (type === "sale" ? "T\u0254n/Sale" : "Ka/Cost"),
    category,
    rawText,
  };
}
