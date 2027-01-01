# Transitional VirtIO-blk read-only journal fixture

The Blood driver checks a fixed QEMU PCI function, negotiates legacy read-only
media, bounds a split virtqueue and DMA buffers to private identity-mapped RAM,
submits one IN request and validates completion. The read-only sector contains
the prior HemoFS synthetic node/commit fields; the existing Blood recovery
predicate distinguishes valid from corrupted CRC records. Absence, valid and
corrupt cases run in separate disposable guests; image hashes must not change.

No modern VirtIO, IOMMU, interrupts, concurrent queues, write/flush path,
native filesystem or physical disks. This is a narrow transport proof.

## Writable journal fixture

The separate writable profile refuses read-only devices and requires the legacy FLUSH feature. It permits reads of three sectors and writes only to redo/commit sectors, through fixed bounce buffers. Each OUT completion must be followed by a distinct successful FLUSH request before the guest emits an acknowledgment. The device is reset between requests; a failed request cannot authorize the next write. The existing read-only smoke remains intact.

Fresh QEMU boots recover old before commit and new after commit, reject repeat writes and corrupted copies, and independently check exact raw sectors and read-only image hashes. Only temporary images are modified. This demonstrates ordered clean-restart persistence, not power-loss durability, modern VirtIO, general device discovery, DMA isolation or a mountable filesystem.

## Four-sector checkpoint and retirement

See [ADR-14](../../../../docs/adr/14-virtio-wal-checkpoint-fixture.md). A fourth, initially zero sector records a verified copy of the durable replacement. The driver still forbids writes to the old home sector and binds each LBA to its fixed RAM buffer. A fresh guest validates and reads back the checkpoint before clearing the commit sector; another guest may clear redo only after commit is empty. Recovery selects the new validated checkpoint even when the log is empty; a corrupted checkpoint can fall back to a still-valid committed log, but cannot authorize cleanup. Existing read-only and three-sector state checks remain (the fourth sector was already zero in the temporary image). No reuse for a third generation is provided.
