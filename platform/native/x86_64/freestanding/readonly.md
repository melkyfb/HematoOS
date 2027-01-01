# Supervisor read-only page fixture

The BIOS bootstrap and SIPI path set CR0.WP. The existing NX supervisor window can seal an exclusively pinned, writable frame as read-only. The operation verifies the root, NX parent, PTE shape, physical ownership, alias absence and CR0.WP before changing the write bit and invalidating the local translation. Retirement makes the still-pinned page writable only to scrub it, then unmaps and frees it. Raw unmap retains ownership, as before.

The system fixture checks readback, repeated seal rejection, release and zeroed reuse. A separate QEMU run requires a present supervisor write page fault (error 0x03, vector 14) after the read-only page was successfully read. Existing NX and unmapped-guard tests remain unchanged.

This is the existing single-CPU managed window; the identity map is not comprehensively W^X, and no SMP shootdown, arbitrary kernel section mapping, UEFI-owned root or real-hardware support is claimed.
