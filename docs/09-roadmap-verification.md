# 09 — Roadmap, tests, and acceptance

Two tracks develop independent evidence. The hosted runtime validates the product; the native track validates kernel autonomy. There are no dates or performance claims before evidence exists.

| Gate | Deliverable | Stop/approval evidence |
|---|---|---|
| H0 | Contracts, schemas, tool policy, fixtures | Positive/negative examples and human review |
| H1 | Offline Milo: capture/retrieval/context + source | Scoped search, temporal versions, ACL, and deletion |
| H2 | Supervisor and persistent tasks | Restart, cancellation, leases, quotas, idempotency |
| H3 | Local tools and HemoShell | Conversational experience, preview, and reversible actions |
| H4 | One real connector under authorization | Draft, bound approval, send/receipt, and uncertain outcome |
| H5 | Global desktop + model gateway + optional sync | Interaction, accessibility, control, offline operation, and security |
| G0.1 | Freestanding toolchain | PE/ELF, intrinsics/ABI, and binary inspection |
| G0.2 | UEFI + minimal kernel | Serial after ExitBootServices, no host runtime |
| G1 | PMM/VMM/IRQ/timer/panic | Isolated memory and controlled exceptions |
| G2 | Ring 3 + scheduler/IPC + RAM shell | Two isolated processes, app crash without kernel crash |
| G3A | VirtIO-blk + HemoFS in an image | WAL and crash recovery, experimental format |
| G3B | Persistent shell | Create/copy/read after reboot and fsck |
| G4 | VirtIO-gpu + input + compositor | Two independent windows |
| G5 | Virtual network, SDK, updates, native HemoAgent | Portability of contracts and policies |
| G6 | SMP, selected hardware, and HemoCompat | Public support matrix; audit before production |

## First useful MVP

Hemo Runtime Linux: conversation and terminal, offline Milo, contextual memory for synthetic documents, persistent tasks, permissions, local actions with evidence, and a simulated connector. Only afterward, an approved real connector. Native MVP: terminal, multitasking, and HemoFS in QEMU; do not present it as an OS for daily use.

## Acceptance by requirement

RF01–07/09–10/14–15: H0–H5. RF08: G3; RF11: G0–G2; RF12: G5; RF13: G6. Domain tests must run on both profiles, with the same fixtures and contract versions.

| Scenario | Criterion |
|---|---|
| Temporal reference | "Yesterday's document" returns the correct version_id, date, source, and time zone |
| Ambiguity | Requests a choice; no premature sending/modification |
| English-first HemoShell | Canonical English commands, subcommands, options, help, and operation IDs; optional localized aliases share the same typed AST and authorization; all [shell acceptance scenarios](06-shell-connect-desktop.md#acceptance-requirements-for-english-first-shell-behavior) pass when implemented |
| Access denied | Another principal's private artifact and embedding never reach the model |
| Approval | Changing contact/file after approval blocks execution |
| Restart/timeout | Reconcile transaction; do not repeat external effect |
| Delegation | Specialist does not increase capabilities |
| Offline | Conversation/lexical file search/local tasks remain available |
| WAL | Interrupt each operation; recover the last consistent commit |
| Kernel | Proposed 100 boots; proposed 10,000 alloc/free operations; isolation and fault tests |
| Build standard | Pinned commit/compiler/dependency hashes; identifiable and reproducible artifacts |

Quantitative targets are proposals to be measured, not results already obtained. Fuzz ELF/PE/GPT/ACPI/USB/HemoFS formats, parsers, and messages; model-check scheduler/IPC/WAL; property-based tests, adversarial fixtures, QEMU integration, and fault injection. Report AI output validation, retrieval quality, latency, energy, and cost by scenario and environment.

## Rules for agent-assisted development

- First the contract + reproducible test; then implementation; then real verification.
- Changes to ABI, disk format, policies, cryptography, and external effects require an ADR and human review.
- Use small branches per task, reviewable commits; do not remove tests just to make them pass.
- No personal data, secrets, unknown downloads, physical disk images, external deployment, or costs without authorization.
- CI pins versions, runs check/lint/test/build, binary inspection, and applicable gates; artifacts include hash, build ID, and log.
- A gate not approved means the prototype is not promoted; do not mark an implementation stage complete merely because code was generated.
- Use English as the default development language, including agent-produced changes, as defined in [AGENTS.md](../AGENTS.md) and [CONTRIBUTING.md](../CONTRIBUTING.md).
