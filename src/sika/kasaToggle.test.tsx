import { describe, it, expect, vi, beforeEach } from "vitest";
import { render } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { RouteSoundPrompter } from "@/components/sika/RouteSoundPrompter";

const speakMock = vi.fn();
let mockEnabled = false;

vi.mock("@/sika/sound", () => ({
  useSound: () => ({
    enabled: mockEnabled,
    speak: speakMock,
    stop: () => {},
    toggle: () => {},
    settings: { rate: 1, pitch: 1, voiceMode: "auto" as const },
    setSettings: () => {},
  }),
}));

const ALL_ROUTES = ["/", "/dashboard", "/inventory", "/record/cost", "/record/sale", "/receipt", "/referral", "/help", "/settings", "/history"];

describe("KASA gate — narration only fires when enabled", () => {
  beforeEach(() => {
    speakMock.mockReset();
    mockEnabled = false;
  });

  it.each(ALL_ROUTES)("KASA OFF: %s does NOT narrate", (path) => {
    mockEnabled = false;
    render(
      <MemoryRouter initialEntries={[path]}>
        <RouteSoundPrompter />
      </MemoryRouter>,
    );
    expect(speakMock).not.toHaveBeenCalled();
  });

  it.each(ALL_ROUTES)("KASA ON: %s narrates the page prompt", (path) => {
    mockEnabled = true;
    render(
      <MemoryRouter initialEntries={[path]}>
        <RouteSoundPrompter />
      </MemoryRouter>,
    );
    expect(speakMock).toHaveBeenCalledTimes(1);
  });

  it("Command-triggered navigation while KASA OFF stays silent", () => {
    mockEnabled = false;
    const { rerender } = render(
      <MemoryRouter initialEntries={["/"]}>
        <RouteSoundPrompter />
      </MemoryRouter>,
    );
    rerender(
      <MemoryRouter initialEntries={["/dashboard"]}>
        <RouteSoundPrompter />
      </MemoryRouter>,
    );
    expect(speakMock).not.toHaveBeenCalled();
  });
});
