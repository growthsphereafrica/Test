import "@testing-library/jest-dom";

Object.defineProperty(window, "matchMedia", {
  writable: true,
  value: (query: string) => ({
    matches: false,
    media: query,
    onchange: null,
    addListener: () => {},
    removeListener: () => {},
    addEventListener: () => {},
    removeEventListener: () => {},
    dispatchEvent: () => {},
  }),
});

// jsdom doesn't implement Audio playback / speechSynthesis — stub them.
class MockAudio {
  src = "";
  muted = false;
  playbackRate = 1;
  currentTime = 0;
  paused = true;
  constructor(src?: string) {
    if (src) this.src = src;
  }
  play() { this.paused = false; return Promise.resolve(); }
  pause() { this.paused = true; }
}
// @ts-ignore override
globalThis.Audio = MockAudio;

Object.defineProperty(window, "speechSynthesis", {
  writable: true,
  value: {
    cancel: () => {},
    speak: () => {},
    getVoices: () => [],
  },
});

if (!("URL" in globalThis)) (globalThis as any).URL = {};
if (typeof URL.createObjectURL !== "function") {
  // @ts-ignore stub
  URL.createObjectURL = () => "blob:mock";
}
