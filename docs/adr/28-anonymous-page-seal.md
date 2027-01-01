# ADR 28 — One-way anonymous page sealing fixture

Status: proposed, native verification required.

Private syscall 23 accepts only an already mapped anonymous page at 0x403000 or 0x405000. It checks the active process generation, running state, root and exact owned NX backing. Drop RW without changing present, user, NX or address; invalidate the local TLB. Repeated sealing is idempotent. No API widens permissions; unmap scrubs the page before a fresh allocation. The automatic allocator treats either exact RO or RW mapping as occupied. Existing syscall copy buffers conservatively require RW even for input, so sealed pages are not accepted by VFS or IPC. No shared memory or cross-CPU shootdown is introduced: the fixture retains one executing owner per root. This is experimental, not a frozen ABI.

Evidence: native fixture checks readable contents, invalid/missing selectors, repeated sealing, buffer refusal, full quota, unmap/reallocation and synchronous write/NX faults with peer survival. No production security claim.
