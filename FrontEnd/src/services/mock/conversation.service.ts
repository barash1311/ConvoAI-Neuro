import { mockQuestions } from "@/fixtures/questions";
import { Answer, MockQuestion } from "@/types";

export const startMockSession = () => `demo-${Date.now().toString(36)}`;
export const getCurrentMockQuestion = (index: number): MockQuestion | null => mockQuestions[index] ?? null;
export const getMockSummary = (answers: Answer[], skipped: string[]) => ({
  confirmed: answers.filter((answer) => answer.confirmed && !answer.skipped),
  skipped,
  topics: Array.from(new Set(answers.map((answer) => mockQuestions.find((q) => q.id === answer.questionId)?.domain).filter(Boolean))) as string[],
});

export const isAmbiguousMockResponse = (value: string) => /\b(maybe|it depends|not sure)\b/i.test(value);
