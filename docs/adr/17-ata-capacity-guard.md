# ATA PIO capacity guard

## Decision

The legacy BIOS storage backend addresses the primary IDE slave with LBA28
and transfers a single sector at a time. Before selecting a data command,
the driver now issues IDENTIFY DEVICE, consumes exactly 256 words, requires
LBA capability (word 49), and obtains the sector count from words 60–61.
The count is capped at the addressable LBA28 ceiling. Missing devices, zero
capacity, busy/error/timeout, and out-of-range requests fail closed.

The capacity is queried for each transfer rather than stored in a global
cache. This deliberately prioritizes correctness over throughput in the
single-CPU polling fixture. It does not add LBA48, DMA, ATAPI, hotplug or
concurrent command ownership.

## Verification

The storage fixture runs with no slave and with a private 1 MiB raw IDE
disk. It checks the exact identified capacity, the last valid sector, the
first invalid sector for both read and write, read-buffer preservation,
and successful traffic after rejection. Host assertions confirm the
image size, intended sector update, and unchanged remaining sectors.

The caller still owns the mapped, aligned 512-byte physical buffer;
this guard is not a general DMA or virtual memory ownership validator.
