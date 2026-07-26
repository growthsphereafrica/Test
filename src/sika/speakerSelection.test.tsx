import { describe, it, expect, vi, beforeEach } from "vitest";
import { act, render, renderHook } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { SoundProvider, useSound, SPEAKER_IDS } from "@/sika/sound";
import { RouteSoundPrompter } from "@/components/sika/RouteSoundPrompter";

const fetchMock = vi.fn();

beforeEach(async () => {
  fetchMock.mockReset();
  fetchMock.mockResolvedValue(
    new Response(new Uint8Array([1, 2, 3, 4]), {
      status: 200,
      headers: { "Content-Type": "audio/wav" },
    }),
  );
  // @ts-ignore
  globalThis.fetch = fetchMock;
  // Reset the in-module audio cache between tests so identical phrases re-fetch.
  vi.resetModules();
  window.localStorage.clear();
});

function lastBody() {
  const calls = fetchMock.mock.calls;
  return JSON.parse(calls[calls.length - 1][1].body);
}

describe("Speaker selection — Female vs Male change the TTS payload", () => {
  it("Female speaker sends speaker_id = twi_speaker_5", async () => {
    const { SoundProvider: SP, useSound: us } = await import("@/sika/sound");
    const { result } = renderHook(() => us(), { wrapper: SP });
    await act(async () => {
      result.current.setSettings({ speaker: "female" });
    });
    await act(async () => {
      await result.current.speak("Sɔ hwɛ ɔbaa.");
    });
    expect(lastBody()).toMatchObject({
      text: "Sɔ hwɛ ɔbaa.",
      language: "tw",
      speaker_id: "twi_speaker_5",
    });
  });

  it("Male speaker uses the original GhanaNLP default voice with no speaker_id", async () => {
    const { SoundProvider: SP, useSound: us } = await import("@/sika/sound");
    const { result } = renderHook(() => us(), { wrapper: SP });
    await act(async () => {
      result.current.setSettings({ speaker: "male" });
    });
    await act(async () => {
      await result.current.speak("Sɔ hwɛ ɔbarima.");
    });
    expect(lastBody()).toMatchObject({
      text: "Sɔ hwɛ ɔbarima.",
      language: "tw",
    });
    expect(lastBody()).not.toHaveProperty("speaker_id");
  });

  it("Switching speaker re-fetches the same phrase (cache is per-speaker)", async () => {
    const { SoundProvider: SP, useSound: us } = await import("@/sika/sound");
    const { result } = renderHook(() => us(), { wrapper: SP });

    await act(async () => { result.current.setSettings({ speaker: "female" }); });
    await act(async () => { await result.current.speak("Onipa."); });
    await act(async () => { result.current.setSettings({ speaker: "male" }); });
    await act(async () => { await result.current.speak("Onipa."); });

    expect(fetchMock).toHaveBeenCalledTimes(2);
    const ids = fetchMock.mock.calls.map((c) => JSON.parse(c[1].body).speaker_id);
    expect(ids).toEqual(["twi_speaker_5", undefined]);
  });

  it("exports the expected speaker ID map", () => {
    expect(SPEAKER_IDS).toEqual({ female: "twi_speaker_5", male: undefined });
  });
});

const ROUTE_PROMPTS: Array<[string, RegExp]> = [
  ["/", /Akwaaba/i],
  ["/dashboard", /Adwuma Ho Nsɛm/i],
  ["/inventory", /Stock/i],
  ["/record/cost", /Twerɛ ka a wobo/i],
  ["/record/sale", /Twerɛ nneɛma a woatɔn/i],
  ["/receipt", /Risit/i],
  ["/referral", /Nkamfo/i],
  ["/help", /Mboa/i],
  ["/settings", /Nhyehyɛeɛ/i],
  ["/history", /Nsɛm a atwam/i],
  ["/login", /phone nɔma/i],
];

function PrimeKasa({ speaker }: { speaker: "female" | "male" }) {
  const { toggle, setSettings } = useSound();
  // Run once on mount: pick speaker, then unlock KASA so the prompter speaks.
  if (!(globalThis as any).__primed) {
    (globalThis as any).__primed = true;
    setSettings({ speaker });
    toggle();
  }
  return null;
}

describe("Per-page narration uses the selected speaker on every relevant page", () => {
  beforeEach(() => {
    (globalThis as any).__primed = false;
  });

  for (const speaker of ["female", "male"] as const) {
    const expectedId = SPEAKER_IDS[speaker];

    it.each(ROUTE_PROMPTS)(
      `[${speaker}] %s narrates expected prompt with ${expectedId}`,
      async (path, pattern) => {
        await act(async () => {
          render(
            <MemoryRouter initialEntries={[path]}>
              <SoundProvider>
                <PrimeKasa speaker={speaker} />
                <RouteSoundPrompter />
              </SoundProvider>
            </MemoryRouter>,
          );
          // Allow toggle's Akwaaba fetch + the route prompt fetch to flush.
          await Promise.resolve();
          await Promise.resolve();
          await Promise.resolve();
        });

        // First call is the Akwaaba unlock, subsequent calls are page prompts.
        const bodies = fetchMock.mock.calls.map((c) => JSON.parse(c[1].body));
        // Every call must use the selected speaker.
        for (const b of bodies) {
          expect(b.speaker_id).toBe(expectedId);
          expect(b.language).toBe("tw");
        }
        // At least one call narrates the page prompt.
        const matched = bodies.some((b) => pattern.test(b.text));
        expect(matched).toBe(true);
      },
    );
  }
});
