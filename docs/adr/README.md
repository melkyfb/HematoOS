# Architecture decision records

Status: **v0.2 proposal baseline**. Vision and naming decisions reflect the defined direction; implementation, normative choices, and exceptions still require evidence/review.

| ADR | Decision | Status | Consequence |
|---|---|---|---|
| ADR-01 | Agent-native: intent as the primary interface | Direction defined | Desktop and terminal coexist |
| ADR-02 | Deterministic kernel; AI isolated in services | Recommended proposal | LLM does not control privileges |
| ADR-03 | Hosted product first; native kernel in parallel | Recommended proposal | Validate value before bare-metal |
| ADR-04 | HemoFS: named volumes + B-Tree/WAL | Direction defined | Experimental format and crash testing |
| ADR-05 | HemoGuard: broker, capabilities, and approvals | Recommended proposal | Model is not authority |
| ADR-06 | Modular monorepo; Milo and toolchain separate | Recommended proposal | Shared contracts and CI |
| ADR-07 | Milo as the replaceable primary agent | Direction defined | Adapter contract and isolation |
| ADR-08 | Original Blood code; audited crypto requires an explicit decision | Exception pending | Native profile remains experimental until validation |
| ADR-09 | HemoCompat in subsets, after MVP | Recommended proposal | Per-program matrix |
| ADR-10 | Local-first data with opt-in synchronization | Recommended proposal | Privacy and export |
| ADR-11 | [Contain selected synchronous process faults](11-user-fault-containment.md) | Proposed | Terminate one process instead of the guest for selected Ring 3 exceptions |
| ADR-12 | [Experimental scalar Blood UEFI application bridge](12-uefi-scalar-bridge.md) | Proposed | OVMF-only PE32+ proof of concept |

| ADR-30 | [Bounded wide standalone BIOS staging](30-bios-wide-standalone-kernel.md) | Proposed | 127-sector standalone read; embedded-user limits unchanged |
| ADR-31 | [Private native HemoFS text-log experiment](31-native-hemofs-text-log.md) | Proposed | Bounded append-only persistence and fail-closed recovery, not a stable format |
| ADR-32 | [Integrated BIOS HemoDesktop graphics checkpoint](32-bios-desktop-checkpoint.md) | Proposed | Exclusive VGA session, canonical shared renderer, real scanout tests |
| ADR-33 | [Volatile native HemoGuard proposal boundary](33-native-hemoguard-proposal.md) | Proposed | One synthetic immutable action, explicit approval, private RAM effect, no real agent |
| ADR-34 | [Live pointer and window controls in the BIOS desktop](34-bios-desktop-pointer.md) | Proposed | Shared PS/2 controller, cursor, drag, focus, minimize/restore and scanout checks |

Each implemented ADR should have its own document with context, options considered, decision, impact, requirements, threat model, tests, evidence, owners, date, and reversal condition. Do not change a frozen contract without an additional ADR.

See the [ADR-06 native prototype proposal](06-native-prototype.md).
