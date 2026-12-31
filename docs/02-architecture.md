# 02 — Overall architecture and trust boundaries

## Logical architecture

```mermaid
flowchart TB
  U["User"] --> UI["HemoDesktop / HemoShell"]
  UI --> S["HemoAgent: supervisor / Milo or alternative provider"]
  S --> M["HemoMemory: authorized search"]
  S --> F["HemoFlow: tasks and events"]
  S --> G["HemoGuard: execution broker"]
  F --> G
  G --> C["HemoConnect / tools / apps"]
  M --> FS["HemoFS / catalog"]
  C --> FS
  G --> A["Audit and receipts"]
  S --> P["Model gateway"]
  C --> K["ABI / IPC / system calls"]
  FS --> K
  K --> H["HemoKernel / HAL / hardware"]
```

Agents do not invoke privileged instructions. Models produce planning data, never credentials or authority. The broker validates actions with non-probabilistic rules. Context sent to the model is classified and minimized according to policy. Local and remote models are interchangeable.

## Two platforms, one domain

| Profile | Goal | Host |
|---|---|---|
| Hemo Runtime (hosted) | Validate the experience, memory, tools, and execution | Linux + process/service sandbox |
| HematoOS Native | Independent OS and native services | Freestanding Blood kernel + UEFI/QEMU |

The hosted platform **is not** native HematoOS. The domain (intents, tasks, policies, objects) should depend on service contracts; storage, process, network, clock, and UI adapters vary by profile. Do not emulate kernel isolation with mere flags in code. On the hosted profile, use isolation actually enforced by the host system. On the native profile, capabilities and IPC must be enforced by the kernel.

## Responsibility model

| Layer | Trust | Rule |
|---|---|---|
| Firmware, CPU, compiler, kernel | Execution TCB | Auditing, binary tests; no inference |
| Security and persistence services | Policy/state TCB | Minimal interfaces, typed errors |
| Agent runtime | Not trusted to escalate privileges | Least privilege; no direct secret access |
| LLM, content, remote connectors | Untrusted inputs | Schema validation, approval, sandbox |
| UI | Human interaction | Displays scope; approval bound to the action |

TCB = trusted computing base. Blood's ownership and effects help in reviewing contracts, but do not prove physical isolation or the absence of compiler bugs.

## Logical class/object model

```mermaid
classDiagram
  class Principal {
    +id
    +kind
    +trust_level
  }
  class Agent {
    +agent_id
    +policy_id
    +state
  }
  class Task {
    +task_id
    +status
    +budget
    +deadline
    +revision
  }
  class Artifact {
    +object_id
    +version
    +content_hash
    +volume_id
  }
  class Capability {
    +scope
    +rights
    +expires_at
    +generation
  }
  class Action {
    +action_id
    +tool_id
    +payload_hash
    +idempotency_key
  }
  class Receipt {
    +status
    +external_reference
    +verified_at
  }
  Principal "1" --> "*" Agent
  Agent "1" --> "*" Task
  Task "1" --> "*" Action
  Action "*" --> "*" Artifact
  Principal "1" --> "*" Capability
  Action "1" --> "0..1" Receipt
```

Purely synthetic example: task T42 has action A1 locating object F7/v3 and action A2 sending the same object to an authorized contact. Capability C9 covers reading F7/v3. Approval of A2 does not transfer rights to another version or recipient.

## Essential interfaces (proposed)

- ObjectStore.resolve / openVersion / copy / write / list / deleteRecoverable.
- ContextIndex.search(principal, scope, query, limit) → authorized references.
- TaskStore.create / transition(expectedRevision) / cancel / recover.
- ToolRegistry.describe / validate / dryRun / invoke / reconcile.
- PolicyBroker.evaluate(principal, task, action) → Deny | Allow | NeedsApproval.
- ApprovalStore.issue / approve / consume / revoke.
- ModelGateway.infer(policy, minimizedContext, schema) → typed proposal.
- EventBus.publish / subscribe / acknowledge / replayByCursor.
- Audit.append / inspect / redact / export.
- Kernel ABI: versioned handles and buffers; user pointers are never trusted.

The structures above are conceptual contracts, not implemented signatures. Error types, binary format, quotas, and cancellation semantics must be formalized before freezing the ABI.
