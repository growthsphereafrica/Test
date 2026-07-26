import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Check, Loader2, Mic, MicOff, Pencil, RotateCcw } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Sheet, SheetContent, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { NumberBadge } from "@/components/sika/NumberBadge";
import { useWebSpeechDictation } from "@/sika/useWebSpeechDictation";
import { useSound } from "@/sika/sound";
import { useToast } from "@/hooks/use-toast";
import { useRegisterPageActions } from "@/sika/usePageActions";
import { useInventory } from "@/sika/useInventory";
import { matchInventoryName, parseLabel, parseNumber } from "@/sika/parseValue";

export type GuidedMode = "stock" | "cost" | "sale";

export type GuidedResult = {
  mode: GuidedMode;
  itemName?: string;
  itemId?: string;       // sale: matched inventory id
  qty?: number;
  costPerUnit?: number;
  amount?: number;       // cost mode: amount; sale mode: qty * unitPrice
  description?: string;  // cost mode
};

type StepKind = "text" | "number" | "inventory-pick";
type Step = {
  key: keyof GuidedResult;
  kind: StepKind;
  label: string;     // English
  twiPrompt: string; // Spoken Twi
  placeholder: string;
};

const STEPS: Record<GuidedMode, Step[]> = {
  stock: [
    { key: "itemName", kind: "text", label: "Item / Adeɛ", twiPrompt: "Bɔ adeɛ no din.", placeholder: "e.g. Rice" },
    { key: "qty", kind: "number", label: "Quantity / Dodoɔ", twiPrompt: "Bɔ dodoɔ.", placeholder: "e.g. 20" },
    { key: "costPerUnit", kind: "number", label: "Cost per unit / Boɔ", twiPrompt: "Bɔ boɔ baako.", placeholder: "e.g. 50" },
  ],
  cost: [
    { key: "description", kind: "text", label: "Description / Asɛm", twiPrompt: "Ka deɛ wotuaa ho ka.", placeholder: "e.g. Transport" },
    { key: "amount", kind: "number", label: "Amount / Sika", twiPrompt: "Bɔ sika dodoɔ.", placeholder: "e.g. 20" },
  ],
  sale: [
    { key: "itemName", kind: "inventory-pick", label: "Item / Adeɛ", twiPrompt: "Bɔ adeɛ a woatɔn no din.", placeholder: "e.g. Rice" },
    { key: "qty", kind: "number", label: "Quantity / Dodoɔ", twiPrompt: "Bɔ dodoɔ a woatɔn.", placeholder: "e.g. 5" },
  ],
};

const TITLES: Record<GuidedMode, string> = {
  stock: "Fa stock ka ho / Add Stock (Voice)",
  cost: "Twerɛ ka (Kasa) / Record Cost (Voice)",
  sale: "Twerɛ tɔn (Kasa) / Record Sale (Voice)",
};

export function GuidedVoiceSheet({
  mode,
  open,
  onOpenChange,
  onComplete,
}: {
  mode: GuidedMode;
  open: boolean;
  onOpenChange: (v: boolean) => void;
  onComplete: (r: GuidedResult) => void;
}) {
  const steps = STEPS[mode];
  const { speak, stop: stopSpeak } = useSound();
  const { toast } = useToast();
  const dictation = useWebSpeechDictation({ lang: "en-GH" });
  const { list: inventoryList } = useInventory();

  const [stepIdx, setStepIdx] = useState(0);
  const [values, setValues] = useState<GuidedResult>({ mode });
  const [editText, setEditText] = useState("");
  const [reviewing, setReviewing] = useState(false);
  const promptedRef = useRef<number>(-1);
  const echoedRef = useRef<string>("");
  const errorSpokenRef = useRef<string>("");
  const reviewSpokenRef = useRef(false);

  const step = steps[stepIdx];
  const micBusy = dictation.isListening || dictation.status === "starting";

  // Reset when opened
  useEffect(() => {
    if (!open) {
      dictation.stop();
      stopSpeak();
      setStepIdx(0);
      setValues({ mode });
      setEditText("");
      setReviewing(false);
      promptedRef.current = -1;
      echoedRef.current = "";
      errorSpokenRef.current = "";
      reviewSpokenRef.current = false;
      return;
    }
  }, [open, mode]);

  // Narrate prompt when step changes. Do NOT auto-start the mic — browsers
  // block SpeechRecognition.start() outside a user gesture, which causes the
  // blinking/no-audio loop. User taps the mic button to begin listening.
  useEffect(() => {
    if (!open || reviewing) return;
    if (promptedRef.current === stepIdx) return;
    promptedRef.current = stepIdx;
    echoedRef.current = "";
    errorSpokenRef.current = "";
    setEditText("");
    dictation.reset();
    const s = steps[stepIdx];
    speak(s.twiPrompt);
  }, [open, stepIdx, reviewing, steps]);

  // When user stops speaking, push finalText into editable chip
  useEffect(() => {
    if (!open || reviewing) return;
    if (micBusy) return;
    if (!dictation.finalText.trim()) return;
    if (editText) return;
    setEditText(dictation.finalText.trim());
  }, [micBusy, dictation.finalText, open, reviewing, editText]);

  // Echo back what was heard, so the user can confirm or redo
  useEffect(() => {
    if (!open || reviewing || micBusy) return;
    const txt = (editText || dictation.finalText).trim();
    if (!txt) return;
    if (echoedRef.current === txt) return;
    echoedRef.current = txt;
    let spoken: string;
    if (step.kind === "number") {
      spoken = parsedForStep != null
        ? `Mate sɛ: ${parsedForStep}. Sɛ ɛyɛ a, mia 1. Sɛ wopɛ sɛ wokasa bio a, mia 2.`
        : `Mante nɔma biara. Yɛ bio — mia 2.`;
    } else if (step.kind === "inventory-pick" && parsedForStep && typeof parsedForStep === "object") {
      spoken = `Mate sɛ: ${(parsedForStep as any).name}. Sɛ ɛyɛ a, mia 1. Sɛ ɛnyɛ a, mia 2.`;
    } else {
      spoken = `Mate sɛ: ${txt}. Sɛ ɛyɛ a, mia 1. Sɛ ɛnyɛ a, mia 2.`;
    }
    speak(spoken);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [editText, dictation.finalText, micBusy, open, reviewing]);

  // If the browser heard audio but did not return words, give spoken feedback too.
  useEffect(() => {
    const heardText = (editText || dictation.finalText || dictation.partial).trim();
    if (!open || reviewing || micBusy || !dictation.error || heardText) return;
    if (errorSpokenRef.current === dictation.error) return;
    errorSpokenRef.current = dictation.error;
    speak("Mante nea wokae no yie. Mia 2 na kasa bio, anaa mia Ka na bɔ no bio.");
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [dictation.error, dictation.finalText, dictation.partial, editText, micBusy, open, reviewing]);

  const liveText = editText || dictation.finalText || dictation.partial;

  // Compute parsed value for the current step from current chip text
  const parsedForStep = useMemo(() => {
    const txt = (editText || dictation.finalText).trim();
    if (!txt) return null;
    if (step.kind === "number") return parseNumber(txt);
    if (step.kind === "inventory-pick") {
      const matched = matchInventoryName(txt, inventoryList);
      return matched ? matched : parseLabel(txt);
    }
    return parseLabel(txt);
  }, [editText, dictation.finalText, step, inventoryList]);

  const canConfirm = useMemo(() => {
    if (step.kind === "number") return typeof parsedForStep === "number" && parsedForStep > 0;
    return Boolean(parsedForStep);
  }, [parsedForStep, step]);

  const handleConfirm = useCallback(() => {
    if (!canConfirm) return;
    const updated: GuidedResult = { ...values };
    if (step.kind === "number") {
      (updated as any)[step.key] = parsedForStep as number;
    } else if (step.kind === "inventory-pick") {
      if (parsedForStep && typeof parsedForStep === "object" && "id" in parsedForStep) {
        updated.itemId = (parsedForStep as any).id;
        updated.itemName = (parsedForStep as any).name;
        updated.costPerUnit = (parsedForStep as any).costPerUnit;
      } else {
        updated.itemName = String(parsedForStep);
      }
    } else {
      (updated as any)[step.key] = parsedForStep;
    }
    setValues(updated);
    dictation.stop();
    if (stepIdx + 1 < steps.length) {
      setStepIdx(stepIdx + 1);
    } else {
      setReviewing(true);
    }
  }, [canConfirm, parsedForStep, step, values, stepIdx, steps.length, dictation]);

  const handleRedo = useCallback(() => {
    stopSpeak();
    setEditText("");
    echoedRef.current = "";
    errorSpokenRef.current = "";
    dictation.reset();
    dictation.start();
  }, [dictation, stopSpeak]);

  const handleStartListening = useCallback(() => {
    stopSpeak();
    setEditText("");
    echoedRef.current = "";
    errorSpokenRef.current = "";
    dictation.reset();
    dictation.start();
  }, [dictation, stopSpeak]);

  const handleBack = useCallback(() => {
    if (reviewing) {
      setReviewing(false);
      promptedRef.current = -2; // force re-prompt
      return;
    }
    if (stepIdx > 0) {
      setStepIdx(stepIdx - 1);
      promptedRef.current = -2;
    }
  }, [reviewing, stepIdx]);

  const handleSave = useCallback(() => {
    const result: GuidedResult = { ...values };
    if (mode === "sale" && result.qty && result.costPerUnit) {
      result.amount = result.qty * result.costPerUnit;
    }
    onComplete(result);
    onOpenChange(false);
  }, [values, mode, onComplete, onOpenChange]);

  // Speak review summary once when entering review
  useEffect(() => {
    if (!open || !reviewing) {
      reviewSpokenRef.current = false;
      return;
    }
    if (reviewSpokenRef.current) return;
    reviewSpokenRef.current = true;
    const parts: string[] = [];
    if (values.itemName) parts.push(`adeɛ: ${values.itemName}`);
    if (values.description) parts.push(`asɛm: ${values.description}`);
    if (values.qty) parts.push(`dodoɔ: ${values.qty}`);
    if (values.costPerUnit) parts.push(`boɔ: ${values.costPerUnit}`);
    const total = mode === "sale" && values.qty && values.costPerUnit
      ? values.qty * values.costPerUnit
      : values.amount;
    if (total) parts.push(`nyinaa: ${total} cedi`);
    speak(`Mate sɛ: ${parts.join(", ")}. Sɛ ɛyɛ a, mia 1 na fa sie.`);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [reviewing, open]);


  // Register keypad shortcuts while sheet is open
  useRegisterPageActions(
    open
      ? reviewing
        ? [
            { key: "1", label: "Sie / Save", action: handleSave },
            { key: "0", label: "San kɔ akyi / Back", action: handleBack },
          ]
        : [
            { key: "1", label: "Toa so / Next", action: handleConfirm },
            { key: "2", label: "Yɛ bio / Redo", action: handleRedo },
            { key: "0", label: "San kɔ akyi / Back", action: handleBack },
          ]
      : [],
    [open, reviewing, handleSave, handleConfirm, handleRedo, handleBack],
  );

  return (
    <Sheet open={open} onOpenChange={onOpenChange}>
      <SheetContent
        side="bottom"
        className="rounded-t-3xl !left-1/2 !right-auto w-[min(28rem,calc(100vw-1.5rem))] -translate-x-1/2"
        aria-describedby={undefined}
        onInteractOutside={(e) => e.preventDefault()}
      >
        <SheetHeader>
          <SheetTitle>{TITLES[mode]}</SheetTitle>
        </SheetHeader>

        {!dictation.isSupported ? (
          <div className="mt-6 rounded-2xl border border-border bg-muted/20 p-4 text-sm text-muted-foreground">
            Voice not supported on this device.
          </div>
        ) : reviewing ? (
          <ReviewView
            mode={mode}
            values={values}
            onChange={setValues}
            onSave={handleSave}
            onBack={handleBack}
          />
        ) : (
          <div className="mt-5 space-y-4">
            {/* Stepper */}
            <div className="flex items-center gap-1">
              {steps.map((s, i) => (
                <div
                  key={s.key as string}
                  className={`h-1.5 flex-1 rounded-full ${i < stepIdx ? "bg-primary" : i === stepIdx ? "bg-primary/60" : "bg-muted"}`}
                />
              ))}
            </div>

            <div>
              <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">
                STEP {stepIdx + 1} / {steps.length}
              </div>
              <div className="mt-1 text-lg font-extrabold">{step.label}</div>
              <div className="text-sm text-muted-foreground">{step.twiPrompt}</div>
            </div>

            <Card className="rounded-3xl p-4">
              <div className="text-[10px] font-extrabold tracking-[0.22em] text-muted-foreground">
                SYSTEM HEARD
              </div>
              <div className="mt-2 flex items-center gap-2">
                <Input
                  value={editText || dictation.finalText || dictation.partial}
                  onChange={(e) => setEditText(e.target.value)}
                  placeholder={micBusy ? "🎙️ Listening…" : step.placeholder}
                  className="h-12 rounded-xl text-base font-semibold"
                  inputMode={step.kind === "number" ? "decimal" : "text"}
                />
                <Pencil className="h-4 w-4 text-muted-foreground" />
              </div>
              {micBusy && (
                <div className="mt-2 flex items-center gap-2 text-xs font-semibold text-primary">
                  <Loader2 className="h-3 w-3 animate-spin" /> {dictation.status === "starting" ? "Opening mic…" : dictation.status === "hearing" ? "Hearing you…" : "Listening… speak now"}
                </div>
              )}
              {dictation.error && !dictation.isListening && (
                <div className="mt-2 rounded-xl border border-destructive/30 bg-destructive/10 px-3 py-2 text-xs font-semibold text-destructive">
                  {dictation.error}
                </div>
              )}

              {/* Live preview chip */}
              {liveText.trim() && !micBusy && (
                <div className="mt-3 rounded-2xl bg-muted/40 p-3 text-sm">
                  <span className="text-xs text-muted-foreground">Will save as: </span>
                  <span className="font-extrabold">
                    {step.kind === "number"
                      ? parsedForStep != null
                        ? String(parsedForStep)
                        : "⚠ no number detected"
                      : step.kind === "inventory-pick" && parsedForStep && typeof parsedForStep === "object"
                        ? `${(parsedForStep as any).name} (matched)`
                        : String(parsedForStep ?? "")}
                  </span>
                </div>
              )}

              {/* Inventory suggestions for sale mode */}
              {step.kind === "inventory-pick" && inventoryList.length > 0 && (
                <div className="mt-3">
                  <div className="text-[10px] font-extrabold tracking-[0.22em] text-muted-foreground mb-1">
                    OR TAP
                  </div>
                  <div className="flex flex-wrap gap-2">
                    {inventoryList.slice(0, 8).map((it) => (
                      <button
                        key={it.id}
                        type="button"
                        onClick={() => setEditText(it.name)}
                        className="rounded-full border border-border bg-background px-3 py-1 text-xs font-semibold hover:bg-accent"
                      >
                        {it.name}
                      </button>
                    ))}
                  </div>
                </div>
              )}
            </Card>

            {/* Primary action: tap to speak (mic). Must be called directly
                from a user gesture or browsers silently block it. */}
            {micBusy ? (
              <Button
                variant="secondary"
                className="h-14 w-full rounded-2xl text-base font-extrabold"
                onClick={dictation.stop}
              >
                <MicOff className="mr-2 h-5 w-5" /> Gyae / Stop
              </Button>
            ) : (
              <Button
                className="h-14 w-full rounded-2xl text-base font-extrabold"
                onClick={handleStartListening}
              >
                <Mic className="mr-2 h-5 w-5" />
                {liveText.trim() ? "Yɛ bio / Speak again" : "Ka / Tap to speak"}
              </Button>
            )}

            <div className="grid grid-cols-2 gap-2">
              <Button variant="secondary" className="h-12 rounded-2xl" onClick={handleRedo} disabled={micBusy}>
                <NumberBadge n="2" size="sm" />
                <RotateCcw className="ml-2 mr-2 h-5 w-5" /> Redo
              </Button>
              <Button className="h-12 rounded-2xl" disabled={!canConfirm || micBusy} onClick={handleConfirm}>
                <NumberBadge n="1" size="sm" highlight />
                <Check className="ml-2 mr-2 h-5 w-5" />
                {stepIdx + 1 === steps.length ? "Review" : "Next"}
              </Button>
            </div>

            <Button variant="ghost" className="h-10 w-full rounded-2xl text-sm" onClick={handleBack} disabled={stepIdx === 0}>
              <NumberBadge n="0" size="sm" />
              <span className="ml-2">San kɔ akyi / Back</span>
            </Button>
          </div>
        )}
      </SheetContent>
    </Sheet>
  );
}

function ReviewView({
  mode,
  values,
  onChange,
  onSave,
  onBack,
}: {
  mode: GuidedMode;
  values: GuidedResult;
  onChange: (v: GuidedResult) => void;
  onSave: () => void;
  onBack: () => void;
}) {
  const computedAmount =
    mode === "sale" && values.qty && values.costPerUnit ? values.qty * values.costPerUnit : values.amount;

  return (
    <div className="mt-5 space-y-3">
      <div className="text-sm text-muted-foreground">Hwɛ na sɛ ɛyɛ a, sie. / Review and save.</div>

      {values.itemName !== undefined && (
        <Field label="Item / Adeɛ" value={values.itemName ?? ""} onChange={(v) => onChange({ ...values, itemName: v })} />
      )}
      {values.description !== undefined && (
        <Field label="Description / Asɛm" value={values.description ?? ""} onChange={(v) => onChange({ ...values, description: v })} />
      )}
      {values.qty !== undefined && (
        <Field label="Qty / Dodoɔ" value={String(values.qty ?? "")} type="number" onChange={(v) => onChange({ ...values, qty: Number(v) || 0 })} />
      )}
      {values.costPerUnit !== undefined && (
        <Field label="Cost / Boɔ" value={String(values.costPerUnit ?? "")} type="number" onChange={(v) => onChange({ ...values, costPerUnit: Number(v) || 0 })} />
      )}
      {mode === "cost" && (
        <Field label="Amount / Sika" value={String(values.amount ?? "")} type="number" onChange={(v) => onChange({ ...values, amount: Number(v) || 0 })} />
      )}
      {mode === "sale" && computedAmount != null && (
        <div className="rounded-2xl bg-primary/10 p-3 text-sm">
          <span className="text-muted-foreground">Total / Nyinaa: </span>
          <span className="text-lg font-extrabold text-primary">GHS {computedAmount.toFixed(2)}</span>
        </div>
      )}

      <Button className="h-12 w-full rounded-2xl" onClick={onSave}>
        <NumberBadge n="1" size="sm" highlight />
        <span className="ml-2">Sie / Save</span>
      </Button>
      <Button variant="secondary" className="h-12 w-full rounded-2xl" onClick={onBack}>
        <NumberBadge n="0" size="sm" />
        <span className="ml-2">San kɔ akyi / Back</span>
      </Button>
    </div>
  );
}

function Field({
  label,
  value,
  onChange,
  type = "text",
}: {
  label: string;
  value: string;
  onChange: (v: string) => void;
  type?: "text" | "number";
}) {
  return (
    <div className="space-y-1">
      <div className="text-[11px] font-extrabold tracking-[0.22em] text-muted-foreground">{label}</div>
      <Input
        type={type}
        inputMode={type === "number" ? "decimal" : "text"}
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className="h-12 rounded-xl text-base font-semibold"
      />
    </div>
  );
}
