import { useCallback, useEffect, useMemo, useState } from "react";
import { Loader2, Mic, MicOff, Pencil, RotateCcw, Volume2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Sheet, SheetContent, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { Progress } from "@/components/ui/progress";
import { Textarea } from "@/components/ui/textarea";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useToast } from "@/hooks/use-toast";
import { useWebSpeechDictation } from "@/sika/useWebSpeechDictation";
import { useTransactions } from "@/sika/useTransactions";
import type { TransactionType } from "@/sika/types";
import { parseTransactionFromText } from "@/sika/parseTransactionFromText";
import { labels } from "@/sika/labels";
import { useSound } from "@/sika/sound";
import { useRegisterPageActions } from "@/sika/usePageActions";

function confidenceLabel(c: number | null) {
  if (c === null) return null;
  if (c >= 0.85) return { text: "High", color: "text-green-600" };
  if (c >= 0.6) return { text: "Medium", color: "text-yellow-600" };
  return { text: "Low — edit below", color: "text-red-500" };
}

export function RecordVoiceSheet({ open, onOpenChange, title, autostart, type }: { open: boolean; onOpenChange: (v: boolean) => void; title: string; autostart?: boolean; type: TransactionType }) {
  const { toast } = useToast();
  const { add } = useTransactions();
  const { speak, stop: stopSpeak } = useSound();
  const dictation = useWebSpeechDictation({ lang: "en-GH" });
  const [confirmedText, setConfirmedText] = useState("");
  const [editedText, setEditedText] = useState("");
  const [isEditing, setIsEditing] = useState(false);
  const micBusy = dictation.isListening || dictation.status === "starting";

  const displayText = useMemo(() => {
    if (editedText) return editedText;
    return confirmedText || dictation.finalText || dictation.partial;
  }, [editedText, confirmedText, dictation.finalText, dictation.partial]);

  const parsed = useMemo(
    () => displayText.trim() ? parseTransactionFromText({ text: displayText.trim(), type }) : null,
    [displayText, type],
  );

  const [pendingAutostart, setPendingAutostart] = useState(false);

  useEffect(() => {
    if (!open) {
      dictation.stop();
      setConfirmedText("");
      setEditedText("");
      setIsEditing(false);
      setPendingAutostart(false);
      return;
    }
    if (autostart) {
      setPendingAutostart(true);
    }
  }, [open, autostart]);

  useEffect(() => {
    if (!pendingAutostart || !open) return;
    setPendingAutostart(false);
  }, [open, pendingAutostart]);

  useEffect(() => {
    if (!dictation.error) return;
    toast({
      variant: "destructive",
      title: "Voice error",
      description: dictation.error === "no-speech"
        ? "I didn't hear speech. Tap Start to try again."
        : dictation.error,
    });
  }, [dictation.error]);

  // Auto-confirm when listening stops and we have text
  useEffect(() => {
    if (!open || micBusy || confirmedText) return;
    if (dictation.finalText.trim()) {
      setConfirmedText(dictation.finalText.trim());
    }
  }, [micBusy, dictation.finalText, confirmedText, open]);

  const handleSave = useCallback(() => {
    const text = displayText.trim();
    if (!text) return;
    const p = parseTransactionFromText({ text, type });
    add({ type, amount: p.amount, description: p.description, category: p.category, source: "voice", rawText: p.rawText });
    toast({ title: "✓ Saved", description: type === "sale" ? "Sale saved." : "Cost saved." });
    onOpenChange(false);
  }, [displayText, type, add, toast, onOpenChange]);

  const handleRedo = useCallback(() => {
    stopSpeak();
    setConfirmedText("");
    setEditedText("");
    setIsEditing(false);
    dictation.reset();
    dictation.start();
  }, [dictation, stopSpeak]);

  const handleStartListening = useCallback(() => {
    stopSpeak();
    dictation.start();
  }, [dictation, stopSpeak]);

  const handleEditToggle = useCallback(() => {
    if (!isEditing) {
      setEditedText(displayText);
      setIsEditing(true);
    } else {
      setIsEditing(false);
    }
  }, [isEditing, displayText]);

  const confLevel = confidenceLabel(dictation.confidence);
  const confPercent = dictation.confidence !== null ? Math.round(dictation.confidence * 100) : null;

  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent side="bottom" className="rounded-t-3xl !left-1/2 !right-auto w-[min(28rem,calc(100vw-1.5rem))] -translate-x-1/2" aria-describedby={undefined} onPointerDownOutside={(e) => e.preventDefault()} onInteractOutside={(e) => e.preventDefault()}>
        <SheetHeader><SheetTitle>{title}</SheetTitle></SheetHeader>
        {!dictation.isSupported ? (
          <div className="mt-6 rounded-2xl border border-border bg-muted/20 p-4 text-sm text-muted-foreground">
            Voice dictation not supported on this device. Use the Type option instead.
          </div>
        ) : (
          <>
            <SheetActions
              isListening={micBusy}
              hasText={!!displayText.trim()}
              onStartStop={() => (micBusy ? dictation.stop() : handleStartListening())}
              onRedo={handleRedo}
              onSave={handleSave}
              onClear={() => { setConfirmedText(""); setEditedText(""); setIsEditing(false); dictation.reset(); }}
            />
            <div className="mt-6 space-y-4">
              <div className="text-sm font-semibold text-muted-foreground">
                {type === "sale"
                  ? 'Say: "sale 50 rice" or "sold rice for 50 cedis"'
                  : 'Say: "cost 20 transport" or "paid 20 for fuel"'}
              </div>

              <div className="flex items-center gap-2">
                {micBusy ? (
                  <Button type="button" variant="secondary" className="h-12 w-full rounded-2xl" onClick={dictation.stop}>
                    <NumberBadge n="1" size="sm" highlight />
                    <MicOff className="ml-2 mr-2 h-5 w-5" /> Gyae / Stop
                  </Button>
                ) : (
                  <Button type="button" className="h-12 w-full rounded-2xl" onClick={handleStartListening}>
                    <NumberBadge n="1" size="sm" highlight />
                    <Mic className="ml-2 mr-2 h-5 w-5" /> Hyɛ ase / Start
                  </Button>
                )}
              </div>

              <Card className="rounded-3xl border-border p-4 shadow-soft">
                <div className="flex items-center justify-between">
                  <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">SYSTEM HEARD</div>
                  {displayText.trim() && !micBusy && (
                    <button type="button" onClick={handleEditToggle} className="flex items-center gap-1 text-xs font-semibold text-primary">
                      <Pencil className="h-3 w-3" />
                      {isEditing ? "Done" : "Edit"}
                    </button>
                  )}
                </div>

                {isEditing ? (
                  <Textarea
                    className="mt-2 min-h-[60px] rounded-xl border-primary/30 text-base font-semibold"
                    value={editedText}
                    onChange={(e) => setEditedText(e.target.value)}
                    autoFocus
                  />
                ) : (
                  <div className="mt-2 whitespace-pre-wrap text-base font-semibold">
                    {displayText || (micBusy ? "🎙️ Listening… speak now" : "Tap Start to begin")}
                  </div>
                )}

                {micBusy && (
                  <div className="mt-3 flex items-center gap-2 text-xs font-semibold text-primary">
                    <Loader2 className="h-4 w-4 animate-spin" />
                    <span className="animate-pulse">{dictation.status === "starting" ? "Opening mic…" : dictation.status === "hearing" ? "Hearing you…" : "Listening… speak now"}</span>
                  </div>
                )}

                {confPercent !== null && !micBusy && displayText.trim() && (
                  <div className="mt-3 space-y-1">
                    <div className="flex items-center justify-between text-xs">
                      <span className="font-semibold text-muted-foreground">Confidence</span>
                      <span className={`font-extrabold ${confLevel?.color}`}>{confPercent}% — {confLevel?.text}</span>
                    </div>
                    <Progress value={confPercent} className="h-2" />
                  </div>
                )}
              </Card>

              {parsed && displayText.trim() && (
                <div className="rounded-2xl border border-border bg-muted/40 p-3">
                  <div className="text-[10px] font-extrabold tracking-[0.22em] text-muted-foreground">PREVIEW</div>
                  <div className="mt-2 grid grid-cols-2 gap-2 text-sm">
                    <div><span className="text-xs text-muted-foreground">Amount:</span> <span className="font-extrabold">{parsed.amount}</span></div>
                    <div><span className="text-xs text-muted-foreground">Category:</span> <span className="font-extrabold">{parsed.category}</span></div>
                    <div className="col-span-2"><span className="text-xs text-muted-foreground">Desc:</span> <span className="font-semibold">{parsed.description}</span></div>
                  </div>
                </div>
              )}

              <div className="grid grid-cols-2 gap-2">
                <Button type="button" variant="outline" className="h-12 rounded-2xl" disabled={!displayText.trim()} onClick={() => speak(displayText.trim())}>
                  <Volume2 className="mr-2 h-5 w-5" /> PLAY BACK
                </Button>
                <Button type="button" variant="secondary" className="h-12 rounded-2xl" onClick={handleRedo}>
                  <NumberBadge n="2" size="sm" />
                  <RotateCcw className="ml-2 mr-2 h-5 w-5" /> REDO
                </Button>
              </div>

              <Button type="button" className="h-12 w-full rounded-2xl" disabled={!displayText.trim()} onClick={handleSave}>
                <NumberBadge n="3" size="sm" highlight />
                <span className="ml-2">{labels.cta.save}</span>
              </Button>
              <Button type="button" variant="secondary" className="h-12 w-full rounded-2xl" onClick={() => { setConfirmedText(""); setEditedText(""); setIsEditing(false); dictation.reset(); }}>
                <NumberBadge n="4" size="sm" />
                <span className="ml-2">{labels.cta.clear}</span>
              </Button>
            </div>
          </>
        )}
      </SheetContent>
    </Sheet>
  );
}

/** Inner component so page actions are only registered while the sheet is mounted (open). */
function SheetActions({
  isListening, hasText, onStartStop, onRedo, onSave, onClear,
}: {
  isListening: boolean; hasText: boolean;
  onStartStop: () => void; onRedo: () => void; onSave: () => void; onClear: () => void;
}) {
  useRegisterPageActions(
    [
      { key: "1", label: isListening ? "Gyae / Stop" : "Hyɛ ase / Start", action: onStartStop },
      { key: "2", label: "Redo", action: onRedo },
      { key: "3", label: "Sie / Save", action: () => { if (hasText) onSave(); } },
      { key: "4", label: "Popa / Clear", action: onClear },
    ],
    [isListening, hasText, onStartStop, onRedo, onSave, onClear],
  );
  return null;
}
