# ADR-17 — Bounded anonymous user page in the BIOS fixture

Proposed, 2027-01-01. Reserve two E820-validated physical pages at 0x3e0000 and 0x3e1000, one per process slot, separate from the existing six-page root extents. The kernel verifies the running generation and current root. Private syscall 18 maps only virtual 0x403000 as user RW/NX, after scrubbing; syscall 19 unmaps only that page, invalidates its local translation and scrubs the backing. Duplicate maps and missing unmaps fail; the existing data-page-only copy checks are unchanged. Reaping/cancellation scrub before release. The original fault probe still sees the page absent until allocated.

The pre-publication root validator remains unchanged: the optional page must initially be absent. The native tests verify zeroing, duplicate denial, slot isolation, reuse, access after unmap, and execution denial. These are one-owner roots with local TLB invalidation, not a general allocator, mmap ABI or SMP shared-page shootdown. The bootstrap reserves fixed private backing; no arbitrary physical addresses or general user selected mapping. Revert fixture and syscalls together if CI fails.

## Guard-separated pair

This PR reintegrates #52 and extends the ABI allowlist to two virtual pages,
0x403000 and 0x405000. The intervening 0x404000 PTE stays absent. Four reserved
E820-validated backing pages are disjoint across both process slots. Each
page is individually mapped, scrubbed and unmapped; CR3, PID generation and
exact PTE validation remain mandatory, with address-specific TLB invalidation.
The fixture tests independent contents, recycling, teardown, guard-page fault
and non-execution of both pages. The guard is an anonymous-region gap, not a
complete production stack-overflow mitigation or arbitrary mapping API.

## Scoped syscall buffers in anonymous pages

The buffer gate now validates active PID generation and CR3 plus the exact
private data / anonymous backing and RW+NX PTE (apart from hardware A/D).
A range must be contained in a single present allowlisted page; guard, code,
stack, missing mappings, cross-page and overflowing lengths fail before copy.
Actual Ring 3 VFS reads use separate anonymous buffers and the mailbox handoff
fixture sends/receives through its mapped page. These are fixed fixture pages,
not arbitrary user address-space pinning or production copy-in/copy-out.
