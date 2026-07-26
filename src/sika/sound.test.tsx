import { describe, it, expect, vi, beforeEach } from "vitest";
import { act, renderHook } from "@testing-library/react";
import { SoundProvider, useSound } from "@/sika/sound";

const fetchMock = vi.fn();
beforeEach(() => {
  fetchMock.mockReset();
  // @ts-ignore override
  globalThis.fetch = fetchMock;
});

function audioBlobResponse() {
  const buf = new Uint8Array([0, 1, 2, 3]);
  return new Response(buf, { status: 200, headers: { "Content-Type": "audio/wav" } });
}

describe("useSound.speak — TTS narration calls GhanaNLP edge function", () => {
  it("posts Twi text to /functions/v1/ghananlp-tts and plays returned audio", async () => {
    fetchMock.mockResolvedValueOnce(audioBlobResponse());
    const { result } = renderHook(() => useSound(), { wrapper: SoundProvider });

    await act(async () => {
      await result.current.speak("Akwaaba.");
      // microtask flush
      await Promise.resolve();
    });

    expect(fetchMock).toHaveBeenCalledTimes(1);
    const [url, opts] = fetchMock.mock.calls[0];
    expect(String(url)).toMatch(/\/functions\/v1\/ghananlp-tts$/);
    expect(opts.method).toBe("POST");
    const body = JSON.parse(opts.body);
    expect(body).toMatchObject({ text: "Akwaaba.", language: "tw" });
    expect(opts.headers["Content-Type"]).toBe("application/json");
  });

  it("caches repeated phrases so the same text only hits the API once", async () => {
    fetchMock.mockResolvedValue(audioBlobResponse());
    const { result } = renderHook(() => useSound(), { wrapper: SoundProvider });

    await act(async () => {
      await result.current.speak("Mia 1");
      await result.current.speak("Mia 1");
      await Promise.resolve();
    });

    expect(fetchMock).toHaveBeenCalledTimes(1);
  });

  it("toggle(true) warms the route prompt cache via GhanaNLP", async () => {
    fetchMock.mockResolvedValue(audioBlobResponse());
    const { result } = renderHook(() => useSound(), { wrapper: SoundProvider });

    await act(async () => {
      result.current.toggle();
      await Promise.resolve();
      await Promise.resolve();
      await Promise.resolve();
    });

    expect(fetchMock).toHaveBeenCalled();
    const bodies = fetchMock.mock.calls.map((c) => JSON.parse(c[1].body));
    // Every prefetched call is Twi (route prompts are Twi-only).
    expect(bodies.length).toBeGreaterThan(0);
    expect(bodies.every((b) => b.language === "tw")).toBe(true);
  });
});
