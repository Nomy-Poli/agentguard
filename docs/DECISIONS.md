# Architecture Decision Records

Format: `## ADR-NNN – Title` → Context · Decision · Consequences (3–5 lines total).

## ADR-001 – Deterministic Guard outside the LLM
Context: an LLM can be talked out of any instruction in its prompt.
Decision: a pure function `(policy, principal, tool, args, run_state) -> Decision` in agent-api decides every tool call.
Consequences: security does not depend on prompts; the Guard is table-testable; policy changes go through code review.

## ADR-002 – SSE, POST-then-GET, fetch-based client
Context: the UI needs live server→client streaming; client→server traffic is ordinary requests.
Decision: SSE (not WebSockets). `POST` creates a run and `GET .../events` streams it. sdk-core parses SSE over `fetch` so it can send auth headers.
Consequences: works through CloudFront/ALB with plain HTTP; heartbeats keep idle streams open; the client owns its reconnect logic.

## ADR-003 – Persisted run events with Last-Event-ID replay
Context: approval waits can last minutes and connections drop.
Decision: every event is stored in `run_events` with a gap-free per-run `seq` (= SSE `id`). Reconnects replay `seq > Last-Event-ID`, then stream live. The stream stays open during approval waits.
Consequences: reconnects are lossless and the run is independent of the HTTP connection; this costs one DB write per event.

## ADR-004 – Single-instance in-process event bus
Context: live tailing needs pub/sub between the orchestrator and SSE handlers.
Decision: an in-process asyncio bus; agent-api is pinned to exactly one task (min = max = desired = 1).
Consequences: no Redis to run or pay for. Scaling out means Redis pub/sub or Postgres LISTEN/NOTIFY behind the same interface.

## ADR-005 – Money as integer minor units
Context: floats cause rounding errors, and LLMs handle readable amounts better.
Decision: the DB stores integer agorot; tool boundaries use decimal strings (`"89.90"`); Python uses `Decimal`.
Consequences: refund arithmetic is exact. The approval card shows the formatted amount, so a human catches any LLM mistake.

## ADR-006 – Server-injected tool parameters
Context: the LLM must not be able to choose who requested or approved an action.
Decision: `requested_by`, `approved_by`, `approval_id` and `idempotency_key` are absent from the LLM-facing schema. agent-api injects them, and a call where the LLM supplies them is rejected.
Consequences: identity and idempotency cannot be forged through the conversation.

## ADR-007 – Pydantic is the contract source; TS types are generated
Context: Python and TypeScript must agree on the event and tool shapes.
Decision: the Pydantic models are the source of truth; their JSON Schema generates the sdk-core types; CI fails on drift.
Consequences: one definition per contract; regeneration becomes a build step.

## ADR-008 – SQLite per service, ephemeral on AWS
Context: this is a demo, and cost and simplicity matter more than durability.
Decision: `erp.db` and `agent.db` are SQLite files. On AWS they live on task storage and the ERP is reseeded on startup.
Consequences: free and simple, but each service must run as a single task, and data (including the audit log) resets on every deploy or task restart, as the README states. The upgrade path is EFS or RDS.

## ADR-009 – MCP over Streamable HTTP, mcp-erp private
Context: the tool server should deploy separately and stay unreachable from the internet.
Decision: FastMCP with Streamable HTTP, reachable only by agent-api on the private network, which presents a service token.
Consequences: least exposure; there are two services to deploy instead of one.

## ADR-010 – Scripted fake LLM provider
Context: tests and CI must be deterministic and must not need API keys.
Decision: a `FakeProvider` that implements `LLMProvider` and replays YAML scripts matched on the user's text.
Consequences: exact event sequences can be asserted in unit, integration and E2E tests. Real-provider behaviour is covered separately by contract tests.

## ADR-011 – Heuristic injection detection plus run taint
Context: no detector catches every prompt injection.
Decision: weighted regex rules on normalized text scan user input and the configured tool-result fields. A hit quarantines the field and taints the run, and a tainted run is denied write tools.
Consequences: detection is explainable and testable. False negatives are accepted because human approval and taint are the backstop.

## ADR-012 – ECS Express Mode + S3/CloudFront, not App Runner
Context: App Runner is closed to new customers.
Decision: APIs run as containers (ECR, then ECS Express Mode); static apps are served from S3 + CloudFront; everything is in CDK; CI uses GitHub OIDC.
Consequences: services are pinned to one task (ADR-004/008). A spike after Phase 3 checks that Express Mode fits, including that pinning. The fallback is Fargate + ALB.

## ADR-013 – Demo JWT auth with fixed users
Context: roles must be real, but signup is out of scope.
Decision: `POST /v1/auth/demo-token` issues short-lived HS256 JWTs for vera.viewer, sam.support, maya.manager and noa.manager. Two managers make four-eyes approval of a manager's own refund possible. The signing key comes from env.
Consequences: the Guard reads the role from verified claims and never from the chat. The personas are public, so four-eyes is enforced per identity, not per human; the README says so. There is no user management.
