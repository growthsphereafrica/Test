import { describe, it, expect } from "vitest";
import { parseCommand } from "@/components/sika/VoiceCommandMic";

describe("STT parseCommand — voice commands map to keypad keys", () => {
  const cases: Array<[string, string]> = [
    // English digits
    ["mia 0", "0"],
    ["mia 1", "1"],
    ["mia 2", "2"],
    ["mia 3", "3"],
    ["mia 4", "4"],
    ["mia 5", "5"],
    ["mia 6", "6"],
    ["mia 7", "7"],
    ["mia 8", "8"],
    // Spoken English number words
    ["mia one", "1"],
    ["mia three", "3"],
    // Twi number words
    ["mia baako", "1"],
    ["mia mmienu", "2"],
    ["mia anan", "4"],
    // English keyword shortcuts
    ["go to dashboard", "1"],
    ["open stock", "2"],
    ["record cost", "3"],
    ["record sale", "4"],
    ["receipt please", "5"],
    ["referral link", "6"],
    ["help me", "7"],
    ["go home", "0"],
    // Twi keyword shortcuts
    ["abakɔsɛm", "1"],
    ["risit", "5"],
    ["mboa", "7"],
    ["kɔ akyi", "0"],
  ];

  it.each(cases)('"%s" → press %s', (input, expected) => {
    const cmd = parseCommand(input);
    expect(cmd).toEqual({ type: "press", key: expected });
  });

  it("'kasa' is a toggle keyword (not a press)", () => {
    expect(parseCommand("kasa")).toEqual({ type: "keyword", key: "kasa" });
  });

  it("returns null for unrecognised speech", () => {
    expect(parseCommand("hello world")).toBeNull();
  });
});
