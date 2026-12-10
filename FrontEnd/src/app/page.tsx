"use client";

import { ScreeningProvider } from "@/store/screening-store";
import { ScreeningApp } from "@/components/screening-app";

export default function Page() { return <ScreeningProvider><ScreeningApp /></ScreeningProvider>; }
