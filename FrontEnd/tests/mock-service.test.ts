import { describe, expect, it } from "vitest";
import { getCurrentMockQuestion, getMockSummary, isAmbiguousMockResponse, startMockSession } from "@/services/mock/conversation.service";

describe("mock conversation service", () => {
  it("starts a local demo session and exposes fixture questions", () => {
    expect(startMockSession()).toMatch(/^demo-/);
    expect(getCurrentMockQuestion(0)?.id).toBe("q-01");
  });

  it("detects deterministic clarification examples", () => {
    expect(isAmbiguousMockResponse("Maybe, depending on the day")).toBe(true);
    expect(isAmbiguousMockResponse("Usually")).toBe(false);
  });

  it("summarizes confirmed and skipped response ids", () => {
    const summary = getMockSummary([{ questionId: "q-01", questionText: "x", value: "Usually", confirmed: true }], ["q-02"]);
    expect(summary.confirmed).toHaveLength(1);
    expect(summary.skipped).toEqual(["q-02"]);
  });
});
