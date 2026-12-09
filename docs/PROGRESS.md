# Progress (session handoff – update at the end of every session)

## Current phase
Phase 0 – Repo scaffolding (architecture approved, scaffolding not started)

## Done
- AGENTS.md, CLAUDE.md, subagents, settings, verify script.
- Kickoff: `docs/ARCHITECTURE.md` (components, SSE contract, Guard policy, audit, ERP model,
  MCP tools, phases 0–7), ADR-001…013 in `docs/DECISIONS.md`.
- Decisions confirmed: every refund needs manager approval + 5,000 ILS hard cap + four-eyes;
  demo JWT auth; ephemeral SQLite on AWS; SSE stays open during approval waits.
- Gatekeeper review applied: rule-id table, single-task pinning on AWS, demo-identity caveat.
- Confirmed: a fourth demo persona, `noa.manager`, so four-eyes works for manager-requested refunds
  (maya ↔ noa approve each other).

## Next
- Phase 0, step 1: propose a scaffolding plan (pnpm workspace, uv project per app, ruff/mypy/pytest,
  ESLint/Vitest, `.env.example`, CI workflow).
- Extend `scripts/verify.sh` with mypy, `ruff format --check` and `pnpm -r lint`.
- README note: the Stop hook needs Git Bash on PATH on Windows.
- Environment: `python` is not on PATH on this machine (only the Microsoft Store alias). Install
  `uv` and use `uv python install 3.12` as the first Phase 0 step.

## Open questions (recommended default applies until answered)
- Live demo LLM: OpenAI with a rate limit and daily cap, falling back to the fake provider with a banner?
- Gemini adapter: AGENTS.md says "Gemini second". Which phase: Phase 2 alongside OpenAI, or Phase 7?
- Admin live updates via SSE (polling as fallback)?
- ECS Express Mode: spike after Phase 3; fall back to Fargate + ALB if it doesn't fit?
- Widget UI: English; Hebrew data displays correctly; no full RTL?
- Conversation memory: last 20 messages, no summarization?
