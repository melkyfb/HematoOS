# Transitional VirtIO-blk read-only journal fixture

The Blood driver checks a fixed QEMU PCI function, negotiates legacy read-only
media, bounds a split virtqueue and DMA buffers to private identity-mapped RAM,
submits one IN request and validates completion. The read-only sector contains
the prior HemoFS synthetic node/commit fields; the existing Blood recovery
predicate distinguishes valid from corrupted CRC records. Absence, valid and
corrupt cases run in separate disposable guests; image hashes must not change.

No modern VirtIO, IOMMU, interrupts, concurrent queues, write/flush path,
native filesystem or physical disks. This is a narrow transport proof.
