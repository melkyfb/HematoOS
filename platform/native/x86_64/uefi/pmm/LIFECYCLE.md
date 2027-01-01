# Two-frame post-exit lifecycle experiment

The existing PMM smoke now selects two distinct page-aligned candidates in the final UEFI memory map, checks that each is covered exclusively by one conventional descriptor and keeps the loader stack excluded. The bridge reserves at most two slots within the existing 4–128 MiB identity-mapped test window.

After successful ExitBootServices, each claim writes diagnostic endpoint canaries and zeroes and reads back all 512 64-bit words. The Blood test verifies separate first-word markers, rejects duplicate and unaligned requests, releases one page only after full scrubbing, verifies the other page remains unchanged, reclaims the released page, and releases both. The fixed-word accessors deny access before exit or when the page is not owned. The smoke succeeds only on the exact PMM2 debug marker.

Run the existing executable `verify` script with the pinned Blood checkout and QEMU/OVMF dependencies described by the repository.

This is a two-slot boot-time proof, not a general allocator. It does not yet establish CPU page-table permissions, protection from DMA, concurrent allocation, frame reclamation from other descriptor types, or support for real hardware. The Blood policy, not the bridge, validates candidate ownership against the firmware map. A failed scrub pins the slot and fails the boot smoke.

## Eight-frame extent

The original two-slot milestone is superseded by the PMM8 fixture. Blood selects a 256 KiB aligned extent fully covered by exactly one conventional descriptor, rejects any conflicting overlap, and uses the portable extent/bitmap policy to claim the first eight frames. The bridge accepts a single pool registration only after firmware exit, restricts all accesses to its first 32 KiB, pins each claimed frame before scrubbing, and only clears its bit after full release readback. The test exhausts the eight slots, verifies unique markers, recycles a hole, checks neighbor isolation and retires every frame. The other 56 pages are not claimed or exposed. This remains a bounded single-CPU test, not a production allocator or paging implementation.

## Full 64-frame extent

PMM64 supersedes the eight-frame aperture. The bridge exposes precisely the 256 KiB already validated by Blood, including bit 63, and rejects the first byte beyond it. The boot test exhausts the bitmap, recycles the highest frame, scrubs all 64 pages, then claims two disjoint aligned 16-frame runs and verifies one can be retired without changing the other. Run selection is serialized in Blood; the bridge still claims and releases individual frames and a failed scrub fails the boot rather than rolling back a partial run. This is not a multi-extent allocator or a concurrent allocation API.

## Two-extent PMM128

The highest two nonoverlapping aligned 256 KiB extents are selected independently from the same final map. Each must be covered by exactly one conventional descriptor and neither may overlap a reserved descriptor. They may be adjacent or lie in the same descriptor; this is not NUMA discovery. The bridge accepts exactly two registered bases, rejects duplicates and a third registration, and selects the bitmap from the full physical address before touching RAM. The smoke retains the original PMM64 checks and claims 128 pages across both ranges simultaneously, verifies different markers at equal bitmap positions, and verifies release/reclaim isolation. Failed scrubbing pins the frame and fails the smoke. No runtime allocator concurrency, reclaim of firmware memory, or arbitrary physical address exposure is implied.

## Dynamic bounded PMM table

PMM8X imports the PMM128 proof and extends it to a runtime-populated table of
eight distinct aligned 256 KiB extents. Blood discovers each from the immutable
final UEFI map and checks unique conventional coverage; the bridge bounds
table registration and indexes the correct per-extent bitmap. The 128 MiB
OVMF fixture requires eight extents, rejects a validated ninth, holds all
512 pages concurrently, checks distinct markers, scrubs, reclaims and
retires each page. This remains a boot-time bounded table, not an unbounded,
concurrent runtime allocator or physical-hardware support.

## First-fit aligned runs across the live table

Read-only base/free-mask accessors enumerate the registered extents. The
serialized Blood allocator selects an aligned contiguous run from any live
extent and claims every page through the scrubbed bridge. Retirement checks
the whole requested range before touching any page and rejects crossing,
misalignment and mixed ownership. The caller owns the exact run; this is
not a user-facing token API. The fixture exhausts all eight extents, opens a
hole, splits and coalesces availability through bitmap updates, and checks
other live markers before final scrub. A scrub/claim failure stops the proof;
there is no concurrent or rollback-safe production allocator yet.
