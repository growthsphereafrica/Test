import { describe, it, expect, vi, beforeEach } from "vitest";
import { render } from "@testing-library/react";
import { MemoryRouter } from "react-router-dom";
import { RouteSoundPrompter } from "@/components/sika/RouteSoundPrompter";

const speakMock = vi.fn();

vi.mock("@/sika/sound", () => ({
  useSound: () => ({
    enabled: true,
    speak: speakMock,
    stop: () => {},
    toggle: () => {},
    settings: { rate: 1, pitch: 1, voiceMode: "auto" },
    setSettings: () => {},
  }),
}));

const ROUTE_PROMPTS: Array<[string, RegExp]> = [
  ["/", /Akwaaba.*Mia — baako.*Mia — K/i],
  ["/dashboard", /Adwuma Ho Nsɛm.*Mia — baako.*Mia — zero/i],
  ["/inventory", /Stock.*Mia — baako.*Mia — mmienu.*Mia — zero/i],
  ["/record/cost", /Twerɛ ka a wobo.*Mia — baako.*Mia — zero/i],
  ["/record/sale", /Twerɛ nneɛma a woatɔn.*Mia — baako.*Mia — zero/i],
  ["/receipt", /Risit.*WhatsApp.*Mia — zero/i],
  ["/referral", /Nkamfo.*Mia — zero/i],
  ["/help", /Mboa.*Mia — zero/i],
  ["/settings", /Nhyehyɛeɛ.*Mia — zero/i],
  ["/history", /Nsɛm a atwam.*Mia — zero/i],
  ["/login", /phone nɔma/i],
];

describe("Route narration — every page speaks its own Twi prompt", () => {
  beforeEach(() => speakMock.mockReset());

  it.each(ROUTE_PROMPTS)("%s narrates the expected prompt", (path, pattern) => {
    render(
      <MemoryRouter initialEntries={[path]}>
        <RouteSoundPrompter />
      </MemoryRouter>,
    );
    expect(speakMock).toHaveBeenCalledTimes(1);
    expect(speakMock.mock.calls[0][0]).toMatch(pattern);
  });
});
