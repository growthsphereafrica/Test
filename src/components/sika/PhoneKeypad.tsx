import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { cn } from "@/lib/utils";

type Key = "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" | "*" | "0" | "#";
type InputMode = "abc" | "123";

const LETTERS: Record<Key, string> = { "1": "", "2": "ABC", "3": "DEF", "4": "GHI", "5": "JKL", "6": "MNO", "7": "PQRS", "8": "TUV", "9": "WXYZ", "*": "", "0": "+", "#": "" };

function cycleKey(key: Key, currentIndex: number) {
  const letters = LETTERS[key];
  if (!letters) return { nextChar: "", nextIndex: -1 };
  const idx = (currentIndex + 1) % letters.length;
  return { nextChar: letters[idx]!, nextIndex: idx };
}

export function PhoneKeypad({ value, onChange, onSubmit, onClose, className, disabled }: { value: string; onChange: React.Dispatch<React.SetStateAction<string>>; onSubmit: () => void; onClose?: () => void; className?: string; disabled?: boolean }) {
  const [layout, setLayout] = useState<"phone" | "qwerty">("qwerty");
  const [mode, setMode] = useState<InputMode>("abc");
  const [qwertyMode, setQwertyMode] = useState<"letters" | "symbols">("letters");
  const [lastKey, setLastKey] = useState<Key | null>(null);
  const [lastAt, setLastAt] = useState(0);
  const [cycleIndex, setCycleIndex] = useState(-1);
  const replaceLastRef = useRef(false);

  const setValueSafe = useCallback((next: React.SetStateAction<string>) => onChange(next), [onChange]);

  const canCycle = useCallback((key: Key) => lastKey === key && Date.now() - lastAt < 800, [lastAt, lastKey]);

  const applyKey = useCallback((key: Key) => {
    if (disabled) return;
    if (mode === "123") { if (key === "*") { setValueSafe((p) => p.slice(0, -1)); } else { setValueSafe((p) => p + (key === "#" ? "." : key)); } setLastKey(null); setCycleIndex(-1); return; }
    if (key === "*") { setValueSafe((p) => p.slice(0, -1)); setLastKey(null); setCycleIndex(-1); return; }
    if (key === "#") { setValueSafe((p) => (p + " . ").replace(/\s+/g, " ")); setLastKey(null); setCycleIndex(-1); return; }
    if (key === "0") { setValueSafe((p) => p + " "); setLastKey(null); setCycleIndex(-1); return; }
    const letters = LETTERS[key];
    const now = Date.now();
    if (!letters) { setValueSafe((p) => p + key); setLastKey(key); setLastAt(now); setCycleIndex(-1); return; }
    if (canCycle(key)) { const { nextChar, nextIndex } = cycleKey(key, cycleIndex); if (!nextChar) return; replaceLastRef.current = true; setValueSafe((p) => p.slice(0, -1) + nextChar); setCycleIndex(nextIndex); setLastAt(now); return; }
    replaceLastRef.current = false; setValueSafe((p) => p + letters[0]!); setLastKey(key); setLastAt(now); setCycleIndex(0);
  }, [canCycle, cycleIndex, disabled, mode, setValueSafe]);

  useEffect(() => { if (!replaceLastRef.current) { setLastKey(null); setCycleIndex(-1); } replaceLastRef.current = false; }, [value]);

  const keys = useMemo(() => ["1", "2", "3", "4", "5", "6", "7", "8", "9", "*", "0", "#"] as const, []);
  const qwertyRows = [["1","2","3","4","5","6","7","8","9","0"],["q","w","e","r","t","y","u","i","o","p"],["a","s","d","f","g","h","j","k","l"],["z","x","c","v","b","n","m"]];

  return (
    <Card className={cn("rounded-3xl border-border bg-card p-4 shadow-soft", className)}>
      <div className="flex items-center justify-between gap-3">
        <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">KEYPAD</div>
        <div className="flex items-center gap-2">
          <Button type="button" variant={layout === "qwerty" ? "default" : "secondary"} className="h-10 rounded-2xl px-3" onClick={() => { setLayout((l) => l === "phone" ? "qwerty" : "phone"); setLastKey(null); setCycleIndex(-1); }} disabled={disabled}>
            {layout === "phone" ? "QWERTY" : "PHONE"}
          </Button>
          {layout === "phone" && <Button type="button" variant={mode === "123" ? "default" : "secondary"} className="h-10 rounded-2xl px-3" onClick={() => { setMode((m) => m === "abc" ? "123" : "abc"); setLastKey(null); setCycleIndex(-1); }} disabled={disabled}>{mode === "abc" ? "123" : "ABC"}</Button>}
          {onClose && <Button type="button" variant="secondary" className="h-10 rounded-2xl" onClick={onClose}>Close</Button>}
        </div>
      </div>
      {layout === "phone" ? (
        <div className="mt-3 grid grid-cols-3 gap-2">
          {keys.map((k) => (
            <Button key={k} type="button" variant="secondary" className="h-14 rounded-2xl px-3" onClick={() => applyKey(k)} aria-label={`Key ${k}`}>
              <span className="flex w-full flex-col items-center justify-center leading-none"><span className="text-lg font-black">{k}</span><span className="mt-1 text-[10px] font-extrabold tracking-[0.28em] text-muted-foreground">{LETTERS[k] ?? ""}</span></span>
            </Button>
          ))}
        </div>
      ) : (
        <div className="mt-3 space-y-2">
          {qwertyRows.map((row, idx, all) => (
            <div key={idx} className="flex justify-center gap-1.5">
              {row.map((k) => (
                <Button key={k} type="button" variant="secondary" className="h-10 min-w-0 flex-1 rounded-2xl px-0 text-sm font-extrabold" onClick={() => setValueSafe((p) => p + k)} disabled={disabled}>{k}</Button>
              ))}
              {idx === all.length - 1 && <Button type="button" variant="secondary" className="h-10 rounded-2xl px-3 text-sm font-extrabold" onClick={() => setValueSafe((p) => p.slice(0, -1))} disabled={disabled}>⌫</Button>}
            </div>
          ))}
          <div className="flex items-center gap-2">
            <Button type="button" variant="secondary" className="h-10 rounded-2xl px-3" onClick={() => setValueSafe((p) => p + ",")} disabled={disabled}>,</Button>
            <Button type="button" variant="secondary" className="h-10 flex-1 rounded-2xl" onClick={() => setValueSafe((p) => p + " ")} disabled={disabled}>Space</Button>
            <Button type="button" variant="secondary" className="h-10 rounded-2xl px-3" onClick={() => setValueSafe((p) => p + ".")} disabled={disabled}>.</Button>
          </div>
        </div>
      )}
      <div className="mt-2 grid grid-cols-2 gap-2">
        <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={() => { setValueSafe(""); setLastKey(null); setCycleIndex(-1); }}>Clear</Button>
        <Button type="button" className="h-12 rounded-2xl" onClick={onSubmit} disabled={disabled}>Confirm</Button>
      </div>
    </Card>
  );
}
