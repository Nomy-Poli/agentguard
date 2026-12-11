# AGENTS.md – AgentGuard (source of truth for all coding agents)

> Before starting any task, read the latest handoff in `docs/PROGRESS.md`.

## What this project is
AgentGuard – Secure AI Agent Platform. Business users chat with an AI agent that reads
and acts on ERP / e-commerce data (orders, inventory, customers, refunds). A **Guard layer**
sits between the agent and its tools: role-based permissions, human approval for risky
actions, prompt-injection detection, and an audit log.

### Definition of done
- Runs locally with one command (`docker compose up`).
- Live demo on AWS.
- Every claim in the README is implemented and covered by a test.

### Out of scope
- Real ERP integration (mock only), real payments, multi-tenancy, user signup.

## Architecture (monorepo)
- `apps/mcp-erp/`      Python – MCP server + mock ERP (SQLite, seeded data)
- `apps/agent-api/`    Python – FastAPI agent backend (tool-calling loop, SSE, Guard, audit)
- `packages/sdk-core/` TypeScript – headless chat client/state (no UI)
- `packages/sdk-react/` TypeScript – React hooks over sdk-core
- `packages/widget/`   TypeScript – embeddable Web Component (one `<script>` tag)
- `apps/admin/`        React + Vite – approvals, audit log, AI insights (Stretch, see ADR-014)
- `apps/demo-hosts/`   Two host sites that embed the widget
- `e2e/`               Playwright tests
- `infra/`             Docker + AWS CDK (TypeScript)
- `docs/`              ARCHITECTURE.md, PROGRESS.md, DECISIONS.md

## Tech stack
- Python 3.12+, `uv`, FastAPI, Pydantic v2, SQLModel + SQLite, official `mcp` SDK (FastMCP),
  `ruff`, `pytest`, `mypy`.
- LLM behind a provider interface (OpenAI first, Gemini second). Model + key from env only.
- TypeScript strict, pnpm workspaces, Vite, React, ESLint, Vitest.
- Streaming: SSE. Events: `token`, `tool_call`, `tool_result`, `approval_required`,
  `guard_blocked`, `done`, `error`.
- Tests: pytest, Vitest, Playwright.
- Deploy: Docker → ECR → Amazon ECS Express Mode (APIs); S3 + CloudFront (static apps);
  Secrets Manager; CloudWatch. Do NOT use AWS App Runner (closed to new customers).

## Commands (keep updated)
- Python (run inside `apps/mcp-erp` or `apps/agent-api`): `uv sync` · `uv run pytest` ·
  `uv run mypy .` · `uv run ruff check . --fix` · `uv run ruff format .`
- TS: `pnpm install` · `pnpm -r build` · `pnpm -r test` · `pnpm -r lint` · `pnpm -r typecheck` ·
  `pnpm -r format` · `pnpm format:check`
- E2E: `pnpm e2e` · Local stack: `docker compose up --build`
- Full verification: `bash scripts/verify.sh`

## Coding conventions
- Clear, readable code over clever code: short functions, explicit names, no clever one-liners.
- Python: ruff defaults, type hints everywhere, no wildcard imports, docstrings on public functions.
- TypeScript: strict mode, no `any`, named exports, small components.
- Tests live next to the code they test (`tests/` per app/package).
- Error messages should help the user, not leak internals.

## Safety rules (Draft-Only, human in the loop)
- Plan first. At the start of every phase, propose a plan and wait for approval.
- Never `git push`, deploy, or create cloud resources without explicit approval in chat.
- Never commit secrets. Use `.env` (gitignored) + `.env.example`.
- Never claim something works without running it. Show the command and its output.
- Before saying a step is done, ask the `gatekeeper` subagent to review the diff.

## Workflow rules
- Small, reviewable steps. One conventional commit per logical step.
- At the end of every session, update `docs/PROGRESS.md` (done / next / open questions).
- Non-obvious design choice → 3–5 line ADR in `docs/DECISIONS.md`.
