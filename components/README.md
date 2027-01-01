# Portable Blood reference models

These isolated packages are experimental, deterministic building blocks shared by
the hosted and eventual native profiles. They do not change the kernel ABI, define
a disk format, expose a public capability encoding, or execute side effects.

| Package | Initial behavior | Missing integration / evidence |
| --- | --- | --- |
| `hemofs` | Ordered metadata WAL state transitions, recovery classification, idempotent redo decision, CRC-32 | Simulated block device, real durability/flush results, B-Tree, metadata serialization, torn-write tests, VirtIO-blk |
| `hemodesktop` | 32-bit surface bounds, pixel offset and rectangle clipping | Buffer ownership, quotas, signed screen coordinates, input, compositor, GOP/VirtIO-gpu |
| `hemoguard` | Rights subset, exact scopes, generation/expiry, attenuation and action-bound approval predicates | Trusted capability store, canonical action hash, live revocation/lease transactions, AgentProvider and Milo adapter |

The specifications remain authoritative: [HemoFS](../docs/04-memory-filesystem.md),
[HemoGuard](../docs/05-security.md), [HemoDesktop](../docs/06-shell-connect-desktop.md),
and [AgentProvider](../docs/03-agents.md). Numeric event, action, and right values
are local to these reference models, not wire/disk/security contracts.

`components/verify` copies the packages into private temporary directories and
runs the hosted Blood test harness. The CI workflow uses the pinned Blood tooling
and LLVM 23 consistent with the current native verification setup. A successful
hosted test run is not proof of freestanding parity or production safety.

`components/verify-native` builds the pinned fork, compiles a smoke kernel using
these same source files (excluding the hosted test harness), inspects the ELF for
undefined symbols, and boots a synthetic BIOS disk in QEMU with positive and
negative runtime inputs from the debug console. This checks the freestanding
compiler/link path and a narrow runtime slice, not full native test parity.

Next steps: introduce a synthetic flush-aware block device with crash injection,
a bounded offscreen compositor fixture, and a mock AgentProvider whose proposals
are passed to a trusted broker. Reviews and relevant ADRs are required before
persisting data, exposing a new ABI, or enforcing a real authorization policy.
