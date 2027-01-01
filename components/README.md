# Portable Blood reference models

These isolated packages are experimental, deterministic building blocks shared by
the hosted and eventual native profiles. They do not change the kernel ABI, define
a disk format, expose a public capability encoding, or execute side effects.

| Package | Initial behavior | Missing integration / evidence |
| --- | --- | --- |
| `hemofs` | Ordered metadata WAL state transitions, recovery classification, idempotent redo decision, CRC-32 | Five-block version-byte crash fixture; still missing real block device durability, B-Tree, metadata serialization, sector tears and VirtIO-blk |
| `hemodesktop` | 32-bit surface bounds, pixel offset and rectangle clipping | Signed-origin two-window opaque pixel reference; still missing real backing buffers, quotas, input, scanout and GOP/VirtIO-gpu |
| `hemoguard` | Rights subset, exact scopes, generation/expiry, attenuation and action-bound approval predicates | Task transition, revision, provider and lease predicates; still missing trusted capability store, canonical action hash, transactional persistence and actual Milo adapter |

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

The five-block WAL fixture separates volatile and durable state and injects interruption
at every event and failed flushes. It does not model arbitrary sector writes or a B-Tree.
The two-window compositor selects a pixel and hit-test target without reading backing
memory. The task reference model rejects stale provider proposals and prevents retry
of uncertain actions. These remain isolated test models; no external effect is executed.
Next steps: implement byte-backed simulated blocks and B-Tree, an actual offscreen
framebuffer, and a mock provider/broker backed by a transactional task store. Reviews and relevant ADRs are required before
persisting data, exposing a new ABI, or enforcing a real authorization policy.
