export type Language = "en" | "hi" | "hinglish";
export type InteractionMode = "audio" | "audio-text";
export type Screen =
  | "LANDING" | "MODE_SELECTION" | "LANGUAGE_SELECTION" | "CONSENT"
  | "ONBOARDING" | "CONVERSATION_ACTIVE" | "SESSION_COMPLETED" | "SUMMARY";
export type VoiceState = "READY" | "SPEAKING" | "LISTENING" | "PROCESSING" | "AWAITING_CONFIRMATION" | "PAUSED" | "COMPLETED" | "ERROR";

export interface LocalizedText { en: string; hi: string; hinglish: string }
export interface MockOption { id: string; label: LocalizedText }
export interface MockQuestion {
  id: string; order: number; domain: string; text: LocalizedText;
  options: MockOption[]; explanation: LocalizedText; allowSkip: boolean;
}
export interface Answer {
  questionId: string; questionText: string; value: string; optionId?: string;
  confirmed: boolean; skipped?: boolean; explanation?: string;
}
export interface Message {
  id: string; role: "assistant" | "participant" | "system";
  kind?: "normal" | "question" | "confirmation" | "clarification" | "info" | "error";
  text: string; options?: MockOption[]; questionId?: string; createdAt: number;
}
export interface ScreeningState {
  sessionId: string | null; screen: Screen; language: Language | null; mode: InteractionMode | null;
  consent: boolean; onboarding: { age: string; relationship: string };
  questionIndex: number; currentQuestionId: string | null; messages: Message[]; pendingAnswer: Answer | null;
  answers: Answer[]; skipped: string[]; paused: boolean; voiceState: VoiceState;
  showSettings: boolean; showEndDialog: boolean; showRestartDialog: boolean;
}
