# Progress (session handoff – update at the end of every session)

## Current phase
Phase 0 – Repo scaffolding (built and verified locally; first CI run needs an approved push)

## Done
- AGENTS.md, CLAUDE.md, subagents, settings, verify script.
- Kickoff: `docs/ARCHITECTURE.md` (components, SSE contract, Guard policy, audit, ERP model,
  MCP tools, phases 0–7), ADR-001…014 in `docs/DECISIONS.md`.
- Phase 0 scaffolding: uv projects `apps/mcp-erp` and `apps/agent-api` (ruff, mypy strict, pytest);
  pnpm packages `sdk-core`, `sdk-react`, `widget` (TS strict, ESLint, Prettier, Vitest);
  `scripts/verify.sh` extended; CI workflow; ADR-015 and ADR-016. Only placeholder code and tests.
- Versions: uv 0.13.13, Python 3.12, pnpm 12.26.0, Node 24 in CI (`.nvmrc`), TypeScript 6.0
  (typescript-eslint does not support 7 yet). Exact versions are in the lockfiles.

## Decisions (all confirmed by the developer)
- Every refund needs manager approval; above 5,000 ILS is denied outright; four-eyes.
- Demo JWT auth for 4 fixed personas: vera.viewer, sam.support, maya.manager, noa.manager
  (two managers, so a manager's own refund can be approved by the other one).
- AWS: ephemeral SQLite, one task per service; data resets on deploy or restart.
- The SSE stream stays open with heartbeats during approval waits.
- Live demo LLM: OpenAI with a rate limit + daily cap; falls back to the fake provider with a banner.
- Gemini provider: Phase 7.
- Admin live updates: SSE, with polling as a fallback.
- ECS Express Mode: spike after Phase 3; fall back to Fargate + ALB if it doesn't fit.
- Widget: English UI; Hebrew data renders correctly; no full RTL.
- Conversation memory: last 20 messages, no summarization.
- **MVP first (ADR-014).** Stretch, built only after the Phase 6 E2E flow passes:
  audit hash chain + `/v1/audit/verify`, SSE replay with `Last-Event-ID`,
  AI insights page, CI type-drift check. See ARCHITECTURE.md §7.2.

## Next
- Push a branch and open a PR (needs approval in chat), and check that CI is green on the PR.
- Phase 1 – Mock ERP + MCP: propose a plan and wait for approval.
- README note: the Stop hook needs Git Bash on PATH on Windows.

## Open questions
- (none)
