import type { HoverCardLine } from "../../components/IslandHoverCard";
import type { AgentText } from "../../i18n/sections/agent";
import type { AgentSessionSummary, SessionProvider } from "./api";
import { getAgentProviderLabel } from "./status.ts";

const WINDOW_ONLY_PROVIDERS: ReadonlySet<SessionProvider> = new Set([
  "dsh",
  "trae",
  "traeCn",
  "doubao",
]);

export function focusesWindowOnly(session: Pick<AgentSessionSummary, "provider" | "host" | "remoteHost">): boolean {
  if (session.remoteHost || session.provider === "workbuddy" || session.provider === "antigravity") return false;
  if (WINDOW_ONLY_PROVIDERS.has(session.provider)) return true;
  if (session.host) return session.host.kind === "app";
  return false;
}

export function sessionHoverLines(
  session: AgentSessionSummary,
  title: string,
  text: AgentText["sessions"]["hover"],
): HoverCardLine[] {
  const client = getAgentProviderLabel(session.provider);
  const host = session.host?.name;
  const heading = [client === title ? null : client, session.remoteHost, title].filter(Boolean).join(" · ");
  return [
    { text: heading },
    ...(host && host !== client && host !== session.remoteHost ? [{ text: text.host(host), muted: true }] : []),
    ...(session.provider !== "codex" && focusesWindowOnly(session) ? [{ text: text.windowOnly, muted: true }] : []),
  ];
}
