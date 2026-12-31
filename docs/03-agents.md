# 03 — Agents, intents, and durable execution

## Identity and lifecycle

The primary agent persists for a user. Specialists are instantiated on demand with their own role, capabilities, and budget (for example, research, code, organization, or calendar). They do not need global access. An agent is not a process: its identity and tasks outlast a process, model, or session.

Each agent has an ID, owner, role, configuration version, permitted tools, memory sources, preferred model, cost/time limits, queue, and pause/revocation state. User, agent, service, and device identities are distinct.

## Milo as the default and replaceable agent

[Milo](https://github.com/melkyfb/milo) will be the first primary agent. Its README, consulted on 2026-12-31, shows an early-stage local-first prototype: synthetic encrypted storage diagnostics, incorrect-key rejection, text/vector search, and migration recovery. The runtime uses Blood on the Linux desktop and retains Rust helpers/reference contracts; integrations and document Q&A are planned, not ready. HematoOS must not use personal data in these diagnostics or assume future functionality.

HemoAgent will not be synonymous with Milo. Define **AgentProvider** with identity, capability description, start/pause/stop lifecycle, propose(context_refs, objective, schema), advance(task_snapshot), cancel, event, and health. The supervisor maintains task IDs, policies, history, and execution; the provider delivers typed proposals. Model interfaces (ModelGateway) and agent interfaces (AgentProvider) are different. An agent can route models by task.

The user chooses Milo, another installed provider, or a compatible external agent. ChatGPT Dots and Muse are inspirations and **conditional** integration candidates: only if official interfaces, user authorization, terms of use, and compatible contracts exist. Do not claim a ready integration, use of third-party subscriptions, access to private context, or API bypass. A remote connector receives filtered references and minimal data, never kernel control or raw credentials; tool calls pass through the local broker. If an agent API is unavailable, offer explicit adaptation via documented models/tools, without falsely promising the entire product.

Switching agents: pause ongoing tasks or retain the previous executor until a safe state is reached; revoke specific grants, keep portable history and IDs on the host, and select the sources the user authorizes for the new agent. Uncertain tasks await reconciliation. No agent can automatically inherit another provider's private memory. Milo remains an independent project in its own repository, integrated through versioned contracts.

## Task state machine

```mermaid
stateDiagram-v2
  [*] --> CREATED
  CREATED --> PLANNING
  PLANNING --> NEEDS_INPUT
  NEEDS_INPUT --> PLANNING
  PLANNING --> WAITING_APPROVAL
  WAITING_APPROVAL --> READY
  PLANNING --> READY
  READY --> RUNNING
  RUNNING --> VERIFYING
  VERIFYING --> SUCCEEDED
  VERIFYING --> UNKNOWN
  UNKNOWN --> VERIFYING
  RUNNING --> RETRY_WAIT
  RETRY_WAIT --> READY
  RUNNING --> FAILED
  READY --> CANCELLED
  WAITING_APPROVAL --> CANCELLED
  RUNNING --> CANCELLING
  CANCELLING --> CANCELLED
  CANCELLING --> UNKNOWN
```

State persists with a monotonically increasing revision, executor lease, timestamps, deadline, attempts, and idempotency key. Transitions use compare-and-set. A dead worker loses its lease; resumption does not imply repeating uncertain external actions.

Final tasks require evidence. UNKNOWN is neither success nor failure: it requires reconciliation through a provider ID or human verification. Cancellation stops future actions; completed external effects require separate compensation where possible.

## Intent execution

```mermaid
sequenceDiagram
  actor U as User
  participant A as HemoAgent
  participant M as HemoMemory
  participant G as HemoGuard
  participant C as HemoConnect
  U->>A: Natural language request
  A->>M: Search authorized context
  M-->>A: Objects + versions + evidence
  A->>G: Typed plan with recipient and effect
  G-->>U: Preview, scope, confirmation
  U->>G: Bound approval
  G->>C: Execute with temporary permission token
  C-->>G: Receipt or uncertain result
  G-->>A: Recorded state
  A-->>U: Result and evidence
```

Each plan includes a goal, source, steps, dependencies, objects/versions, typed parameters, limits, risks, required approval, idempotency, stopping conditions, and evidence. The model can propose alternative plans; the runtime does not execute free text as shell commands.

## HemoFlow

Local scheduling uses a monotonic clock for durations and civil time + IANA time zone for calendar events. It supports connector, filesystem, and task events. Events have an ID, source, category, timestamp, cursor, and minimal payload. Deduplication and limits per user/workflow. At-least-once delivery; idempotent consumer. Bounded queues, backpressure, DLQ, and audited replay. Recurring workflows have an owner, termination condition, cost limit, and pause button.

Separate actions with external effects from the internal outbox: persist the intent and key before sending; after the response, reconcile and store the receipt. If a service does not offer queryable idempotency, do not automatically attempt contact a second time after a timeout.

## Model routing

Policies select local, compatible GPU/NPU, or remote execution according to sensitivity, required quality, latency, availability, and cost. Do not assume universal NPU acceleration. Per-task and daily budgets; reservations before inference; quota exhaustion handling; explicit fallback without silently changing the privacy boundary. Local models are optional, and execution resources must never compromise the shell and critical services.

The response may contain incomplete, contradictory, or malicious output. Validate JSON/schemas and require sources/references for claims. Audit logs record decisions, actions, and results; they do not require the storage of models' private reasoning.

## Metrics and tests

Verified completion rate, actions without approval (target zero), external duplicates (target zero), recovery after termination, attempted escalation by a child agent, ambiguity resolution, task cost/latency, and ability to operate offline.
