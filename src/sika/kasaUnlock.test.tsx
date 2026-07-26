import { describe, it, expect, vi, beforeEach } from "vitest";
import { act, renderHook } from "@testing-library/react";

let fetchMock: ReturnType<typeof vi.fn>;
let SoundProvider: typeof import("@/sika/sound").SoundProvider;
let useSound: typeof import("@/sika/sound").useSound;

beforeEach(async () => {
  vi.resetModules(); // wipe the in-module audioCache between tests
  fetchMock = vi.fn().mockResolvedValue(
    new Response(new Uint8Array([1, 2, 3, 4]), {
      status: 200,
      headers: { "Content-Type": "audio/wav" },
    }),
  );
  // @ts-ignore override
  globalThis.fetch = fetchMock;
  const mod = await import("@/sika/sound");
  SoundProvider = mod.SoundProvider;
  useSound = mod.useSound;
});

describe("KASA toggle unlocks/locks audio output", () => {
  it("toggle ON triggers an Akwaaba TTS request and warms the route prompt cache", async () => {
    const { result } = renderHook(() => useSound(), { wrapper: SoundProvider });
    expect(result.current.enabled).toBe(false);

    await act(async () => {
      result.current.toggle();
      await Promise.resolve();
      await Promise.resolve();
      await Promise.resolve();
    });

    expect(result.current.enabled).toBe(true);
    expect(fetchMock.mock.calls.length).toBeGreaterThanOrEqual(1);
    const body = JSON.parse(fetchMock.mock.calls[0][1].body);
    expect(body.text).toMatch(/Akwaaba/);
    expect(body.language).toBe("tw");
  });

  it("toggle OFF does NOT make a new TTS request", async () => {
    const { result } = renderHook(() => useSound(), { wrapper: SoundProvider });

    await act(async () => {
      result.current.toggle(); // ON
      await Promise.resolve();
      await Promise.resolve();
      await Promise.resolve();
    });
    const callsAfterOn = fetchMock.mock.calls.length;
    expect(callsAfterOn).toBeGreaterThanOrEqual(1);

    await act(async () => {
      result.current.toggle(); // OFF
      await Promise.resolve();
    });

    expect(result.current.enabled).toBe(false);
    expect(fetchMock.mock.calls.length).toBe(callsAfterOn);
  });
});
