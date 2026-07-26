import { useCallback } from "react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { labels } from "@/sika/labels";

type Props = { open: boolean; onOpenChange: (open: boolean) => void; pathname: string; navigate: (to: any) => void; toggleKasa: () => void };

export function TechKeypad({ open, onOpenChange, pathname, navigate, toggleKasa }: Props) {
  const letters: Record<string, string> = { "2": "ABC", "3": "DEF", "4": "GHI", "5": "JKL", "6": "MNO", "7": "PQRS", "8": "TUV", "9": "WXYZ", "0": "+" };

  const runKey = useCallback((k: string) => {
    if (k.toLowerCase() === "k") { toggleKasa(); return; }
    if (k === "*" || k === "#") return;
    if (k === "0") return navigate(-1);
    if (k === "1") return navigate("/dashboard");
    if (k === "2") return navigate("/inventory");
    if (k === "3") return navigate("/record/cost");
    if (k === "4") return navigate("/record/sale");
    if (k === "5") return navigate("/market");
    if (k === "6") return navigate("/help");
    if (k === "7") return navigate("/settings");
    if (k === "8") { navigate("/"); return; }
  }, [navigate, toggleKasa]);

  if (!open) return null;

  return (
    <Card className="absolute bottom-[5.5rem] left-4 right-4 z-40 rounded-3xl border-border bg-card/95 p-3 shadow-pop backdrop-blur">
      <div className="flex items-center justify-between gap-3">
        <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">{labels.nav.keypad}</div>
        <Button type="button" variant="secondary" className="h-10 rounded-2xl" onClick={() => onOpenChange(false)}>{labels.cta.close}</Button>
      </div>
      <div className="mt-3 grid grid-cols-3 gap-2">
        {(["1","2","3","4","5","6","7","8","9","*","0","#"] as const).map((k) => (
          <Button key={k} type="button" variant="secondary" className="h-14 rounded-2xl px-3" onClick={() => runKey(k)}>
            <span className="flex w-full flex-col items-center leading-none"><span className="text-lg font-black">{k}</span><span className="mt-1 text-[10px] font-extrabold tracking-[0.28em] text-muted-foreground">{letters[k] ?? ""}</span></span>
          </Button>
        ))}
      </div>
      <div className="mt-2 grid grid-cols-2 gap-2">
        <Button type="button" className="h-12 rounded-2xl" onClick={() => runKey("K")}><span className="flex items-center gap-2"><span className="text-lg font-black">K</span> KASA</span></Button>
        <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={() => { navigate("/type"); onOpenChange(false); }}>TYPE</Button>
      </div>
    </Card>
  );
}
