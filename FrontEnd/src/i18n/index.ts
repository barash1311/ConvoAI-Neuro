import en from "./en.json";
import hi from "./hi.json";
import hinglish from "./hinglish.json";
import { Language } from "@/types";

export const translations = { en, hi, hinglish } as const;
export type TranslationKey = keyof typeof en;
export const translate = (language: Language | null, key: TranslationKey) => translations[language ?? "en"][key] ?? en[key];
export const languageName = (language: Language | null) => language === "hi" ? "हिन्दी" : language === "hinglish" ? "Hinglish" : "English";
