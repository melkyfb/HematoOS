# 01 — Vision, requirements, and experience

## Problem

Traditional computers expose implementation details to users: paths, file types, settings, permissions, applications, and maintenance. In many tasks, people know the desired result but must manually decide how to navigate between tools. HematoOS proposes reversing that relationship.

The unit of experience is the intent, not the file path. Storage remains real, explicit, and inspectable; the interface presents objects in context and allows conventional folder access when needed.

## Initial persona

An individual workstation user interested in productivity, development, and personal organization. The initial environment is local, with opt-in connectors; multi-user and team features are explicit future developments, not implicit permissions.

## Journey: a complete external action

1. User: "Send Ana the proposal we finalized yesterday."
2. HemoMemory searches authorized artifacts within the local time window and identifies documents, versions, and projects with evidence.
3. If there are two plausible candidates or contacts with identical names, HemoAgent asks the user to choose. It does not guess or expose unnecessary data.
4. HemoAgent builds a typed plan: select an immutable version, validate the recipient, prepare a draft, request approval, and send.
5. HemoGuard presents the exact recipient, subject, text, file and version, permissions, and external effect.
6. After approval bound to these details, HemoConnect executes the action with the least possible privilege.
7. The system records a receipt, state, and evidence. If the sending outcome is uncertain, it does not blindly retry.
8. HemoDesktop shows a verifiable result and history. The user did not need to know where the file was stored.

This scenario is an acceptance requirement, not currently available functionality.

## Principles

- Goal → plan → authorization → execution → verification → record.
- Conversation is an input/context interface, not an automatic source of authority.
- Document access is determined by capabilities and ACLs, never by vector similarity.
- Identities and permissions persist independently of the AI model.
- Users can cancel, pause, inspect, export, and revoke.
- Without a model or internet connection, maintenance, files, the shell, lexical search, and basic local actions remain operational.
- Do not make replacing the kernel a prerequisite for validating the experience.
- State is maintained locally by default; encrypted synchronization is a future option, not mandatory telemetry.
- Do not collect continuous screenshots, keystrokes, credentials, camera or microphone data, or location by default.

## Functional requirements

| ID | Requirement | Acceptance summary |
|---|---|---|
| RF01 | Conversation and structured commands | Intent resolution with typed output |
| RF02 | Semantic objects and contextual search | Query version, date, project, and source |
| RF03 | Persistent agents | Identity, state, budget, resumable tasks |
| RF04 | Delegated specialists | Rights never exceed those of the parent agent |
| RF05 | Safe local/external execution | Policy and approval |
| RF06 | Asynchronous and scheduled tasks | Restart, timeout, cancellation, idempotency |
| RF07 | Global visual interface | Chat, activity, results, files, and control |
| RF08 | HemoFS and named volumes | Verifiable persistence and recovery |
| RF09 | HemoShell and semantic aliases | Recognized commands without execution through concatenation |
| RF10 | Replaceable models | Local, remote, routing with privacy and budget constraints |
| RF11 | Native kernel | Independent boot, memory, and isolation |
| RF12 | SDK/tasks/apps | Versioned APIs and manifests |
| RF13 | Selective compatibility | Published matrix by application/version |
| RF14 | Data governance | Export, deletion, retention, revocation |
| RF15 | Auditing and recovery | Action evidence and reconciliation |

## Non-functional requirements

| ID | Criterion |
|---|---|
| RN01 | Deterministic kernel without LLM dependency |
| RN02 | Original production code in Blood; normative exceptions made explicit |
| RN03 | No implicit access to networks, files, devices, or keys |
| RN04 | Operations with external effects have preconditions, limits, and receipts |
| RN05 | Persistent data with integrity and interruption recovery |
| RN06 | Versioned interfaces and reproducible builds using pinned tools |
| RN07 | Per-gate metrics: latency, cost, success, false positives, recovery |
| RN08 | Accessibility, keyboard, alternative text, contrast, and focus feedback |
| RN09 | No online model execution without consent and an applicable policy |
| RN10 | Degraded mode: model unavailability does not prevent human control |

## MVP non-goals

Broad Win32/POSIX compatibility; universal GPU driver; uncontrolled automatic publication; destructive autonomous management; invasive telemetry; training a proprietary LLM; replacing a real production workstation OS; experimental networking/cryptography used for real data.
