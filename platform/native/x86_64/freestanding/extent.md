# Contiguous frame extent policy

The portable core now selects 1–64 contiguous pages from a caller-owned free bitmap with power-of-two page alignment. Coverage computes a mask against a bounded validated physical interval, for eventual UEFI descriptor integration; the caller must exclude reserved ranges and overlaps. Release validation rejects free or ineligible bits and requires the exact live token supplied by the owning allocator. The BIOS RAM test selects, scrubs, reuses eight adjacent pages and checks neighboring frame markers.

This does not replace the current dynamic physical allocator or the two-slot UEFI experiment. It is a reference building block: serialization, generation tracking, physical ownership and reserved-range discovery are caller obligations. No DMA or SMP support is implied.
