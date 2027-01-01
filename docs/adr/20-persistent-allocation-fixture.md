# ADR 20 — Private persistent allocation bitmap

Reintegrate the second index WAL transaction from #53. A separate disposable
VirtIO image adds eight allocatable sectors and alternating metadata snapshots
at sectors 5 and 6. A snapshot has domain ID 99, generation, bitmap and CRC
with zero reserved bytes. Two copies must be adjacent and differ by one bit;
a nonempty damaged copy is ambiguous and fails closed. New allocation initializes
and flushes a free block before committing its bit. Release publishes the bit
change without destroying data owned by the preceding snapshot; reallocation
initializes the block before its bit is visible again. No API exposes free data.

The QEMU harness reboots for allocation, release, reuse and inspection and
checks exact images and refusal of corrupt metadata. This adds a private
allocation proof, not a stable disk ABI, production free-space tree, authenticated
metadata, general VFS integration or sector tear recovery. Allocation and index
transactions remain separate; cross-metadata atomicity is future work.

The freestanding checksum reader uses explicitly bounded fixed metadata
addresses and wrapping arithmetic only after validating the address. This
keeps checked-arithmetic runtime dependencies outside the scalar fixture.
The regression matrix includes complete exhaustion, still-unowned staged
bytes, data corruption, duplicate generations and reuse after release.
