# ADR-15 — Retire unscoped word IPC

Status: proposed for maintainer review, 2027-01-01. Owners: HematoOS maintainers. Gate G2.

The original single-byte mailbox selected the opposite slot without any generation-bound grant. Maintaining that legacy path alongside the buffered capability check would preserve an authorization bypass. Adding a second grant implementation would duplicate policy.

Reserve private syscall numbers 2 and 3 and always return ENOSYS. Leave other syscall numbers, user call wrappers and process layouts stable; the old word field remains reserved and zeroed. The trusted bootstrap grants send-only/receive-only rights in the serial fixture, and grants both directions in the two-worker fixture. The latter transfers the existing 64-byte payload and a one-byte acknowledgment over buffered calls 8/9, with exact peer generation and bounded polling. Users cannot grant rights. No compatibility with external applications using the old experimental calls is claimed.

The existing native fixture verifies ENOSYS for both retired calls for every process and preserves negative grants, exact peers, stale generations, isolated data and SMP progress. GNU assembler syntax is locally checked; pinned Blood/QEMU validation is required before approval. This still does not implement a scalable capability table, delegation, revocation races or production IPC. Revert only together with any dependent fixture change; never silently expose the old ABI as a secure interface.
