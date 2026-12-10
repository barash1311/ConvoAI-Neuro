"use client";

import { createContext, useContext, useMemo, useReducer } from "react";
import { getCurrentMockQuestion, isAmbiguousMockResponse, startMockSession } from "@/services/mock/conversation.service";
import { Answer, InteractionMode, Language, Message, Screen, ScreeningState, VoiceState } from "@/types";
import { mockQuestions } from "@/fixtures/questions";

const initialState: ScreeningState = {
  sessionId: null, screen: "LANDING", language: null, mode: null, consent: false,
  onboarding: { age: "", relationship: "" }, questionIndex: 0,
  currentQuestionId: null, messages: [], pendingAnswer: null, answers: [], skipped: [],
  paused: false, voiceState: "READY",
  showSettings: false, showEndDialog: false, showRestartDialog: false,
};

type Action =
  | { type: "GO"; screen: Screen } | { type: "SET_MODE"; mode: InteractionMode }
  | { type: "SET_LANGUAGE"; language: Language } | { type: "SET_CONSENT"; value: boolean }
  | { type: "SET_ONBOARDING"; field: "age" | "relationship"; value: string }
  | { type: "START_CONVERSATION" } | { type: "SUBMIT"; value: string; optionId?: string }
  | { type: "CONFIRM" } | { type: "CHANGE_ANSWER" } | { type: "CLARIFY"; value: string }
  | { type: "REPEAT" } | { type: "SKIP" } | { type: "PAUSE" } | { type: "RESUME" }
  | { type: "SET_VOICE"; value: VoiceState }
  | { type: "TOGGLE_SETTINGS" } | { type: "TOGGLE_END" } | { type: "TOGGLE_RESTART" }
  | { type: "RESTART" } | { type: "RESET_HOME" } | { type: "SWITCH_MODE"; mode: InteractionMode };

const assistantMessage = (text: string, kind: Message["kind"] = "normal", options?: Message["options"], questionId?: string): Message => ({ id: `${Date.now()}-${Math.random()}`, role: "assistant", kind, text, options, questionId, createdAt: Date.now() });
const participantMessage = (text: string): Message => ({ id: `${Date.now()}-${Math.random()}`, role: "participant", text, createdAt: Date.now() });

function reducer(state: ScreeningState, action: Action): ScreeningState {
  switch (action.type) {
    case "GO": return { ...state, screen: action.screen };
    case "SET_MODE": return { ...state, mode: action.mode };
    case "SWITCH_MODE": return { ...state, mode: action.mode, voiceState: action.mode === "audio" ? "READY" : state.voiceState };
    case "SET_LANGUAGE": return { ...state, language: action.language };
    case "SET_CONSENT": return { ...state, consent: action.value };
    case "SET_ONBOARDING": return { ...state, onboarding: { ...state.onboarding, [action.field]: action.value } };
    case "START_CONVERSATION": {
      const question = getCurrentMockQuestion(0);
      if (!question) return state;
      return { ...state, screen: "CONVERSATION_ACTIVE", sessionId: state.sessionId ?? startMockSession(), questionIndex: 0, currentQuestionId: question.id, messages: [...state.messages, assistantMessage(question.text.en, "question", question.options, question.id)], voiceState: state.mode === "audio" ? "SPEAKING" : "READY" };
    }
    case "SUBMIT": {
      if (state.paused || !state.currentQuestionId || state.pendingAnswer) return state;
      const question = getCurrentMockQuestion(state.questionIndex);
      if (!question) return state;
      const answer: Answer = { questionId: question.id, questionText: question.text.en, value: action.value, optionId: action.optionId, confirmed: false };
      const ambiguous = isAmbiguousMockResponse(action.value);
      return { ...state, pendingAnswer: answer, messages: [...state.messages, participantMessage(action.value), ...(ambiguous ? [assistantMessage("Could you explain your answer a little more?", "clarification", question.options, question.id)] : [assistantMessage(`You selected: ${action.value}. Is that correct?`, "confirmation", undefined, question.id)])], voiceState: ambiguous ? "AWAITING_CONFIRMATION" : "AWAITING_CONFIRMATION" };
    }
    case "CLARIFY": {
      if (!state.pendingAnswer) return state;
      const answer = { ...state.pendingAnswer, explanation: action.value };
      return { ...state, pendingAnswer: answer, messages: [...state.messages, participantMessage(action.value), assistantMessage(`You selected: ${answer.value}. Is that correct?`, "confirmation", undefined, answer.questionId)] };
    }
    case "CONFIRM": {
      if (!state.pendingAnswer) return state;
      const confirmed = { ...state.pendingAnswer, confirmed: true };
      const nextIndex = state.questionIndex + 1;
      const next = getCurrentMockQuestion(nextIndex);
      if (!next) return { ...state, pendingAnswer: null, answers: [...state.answers, confirmed], screen: "SESSION_COMPLETED", voiceState: "COMPLETED", messages: [...state.messages, assistantMessage("Thank you. The demonstration conversation is complete.", "info")] };
      return { ...state, pendingAnswer: null, answers: [...state.answers, confirmed], questionIndex: nextIndex, currentQuestionId: next.id, messages: [...state.messages, assistantMessage("Thank you. Let's continue to the next question.", "info"), assistantMessage(next.text.en, "question", next.options, next.id)], voiceState: state.mode === "audio" ? "SPEAKING" : "READY" };
    }
    case "CHANGE_ANSWER": return { ...state, pendingAnswer: null, messages: [...state.messages, assistantMessage("Of course. Please choose a response again.", "info")] };
    case "REPEAT": {
      const question = getCurrentMockQuestion(state.questionIndex);
      return question ? { ...state, messages: [...state.messages, assistantMessage(question.text.en, "question", question.options, question.id)] } : state;
    }
    case "SKIP": {
      const question = getCurrentMockQuestion(state.questionIndex);
      if (!question || !question.allowSkip) return state;
      const nextIndex = state.questionIndex + 1; const next = getCurrentMockQuestion(nextIndex);
      if (!next) return { ...state, skipped: [...state.skipped, question.id], screen: "SESSION_COMPLETED", voiceState: "COMPLETED" };
      return { ...state, skipped: [...state.skipped, question.id], questionIndex: nextIndex, currentQuestionId: next.id, messages: [...state.messages, participantMessage("Skipped for now"), assistantMessage(next.text.en, "question", next.options, next.id)] };
    }
    case "PAUSE": return { ...state, paused: true, voiceState: "PAUSED" };
    case "RESUME": return { ...state, paused: false, voiceState: state.mode === "audio" ? "READY" : "READY" };
    case "SET_VOICE": return { ...state, voiceState: action.value };
    case "TOGGLE_SETTINGS": return { ...state, showSettings: !state.showSettings };
    case "TOGGLE_END": return { ...state, showEndDialog: !state.showEndDialog };
    case "TOGGLE_RESTART": return { ...state, showRestartDialog: !state.showRestartDialog };
    case "RESTART": return initialState;
    case "RESET_HOME": return initialState;
    default: return state;
  }
}

const StoreContext = createContext<{ state: ScreeningState; dispatch: React.Dispatch<Action> } | null>(null);
export function ScreeningProvider({ children }: { children: React.ReactNode }) { const [state, dispatch] = useReducer(reducer, initialState); return <StoreContext.Provider value={{ state, dispatch }}>{children}</StoreContext.Provider>; }
export function useScreening() { const context = useContext(StoreContext); if (!context) throw new Error("useScreening must be used inside ScreeningProvider"); return context; }
export const questionCount = mockQuestions.length;
