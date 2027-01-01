# Pre-publication address-space validation

The BIOS fixed-root and per-process extent fixtures now read back all 2048 entries in the four newly constructed table pages before the root is exposed to a dispatcher. The expected layout contains two supervisor-only identity large pages, exact parent table addresses, one shared RX user code page, one private RW/NX stack page and an optional private RW/NX initialized data page. All other entries must be zero. The validator does not follow arbitrary pointers.

The fixed-root test corrupts and repairs a supervisor U/S bit, text R/W, stack NX, an alias to the peer private frame, an unused entry and a parent pointer before either root is activated. It then executes the existing isolation tests. A failed validation of an acquired extent pins the extent rather than publishing or recycling it. The bootstrap still owns allocation, root publication and retirement.

This is exact validation of a private, freshly initialized layout, not a general page-table walker, virtual memory syscall, TLB shootdown, DMA boundary or active-root audit. Hardware may set accessed/dirty bits after activation. No syscall, ELF or disk ABI changes.
