# Experimental GOP hardware framebuffer smoke

The isolated OVMF/QEMU fixture locates GOP before obtaining the final memory
map. It copies only bounded scalar mode metadata. Blood's existing
HemoDesktop framebuffer validators check geometry, format, address and
capacity; before ExitBootServices a write request must be rejected.
After exit, Blood calculates two visible pixel offsets and two RGB/BGR
colors. A narrow reviewed assembly access boundary independently rejects
misaligned, padding and out-of-range writes and verifies direct 32-bit
framebuffer readback. Successful completion emits exactly GOPS.

Run `BLOOD_SOURCE=/path/to/pinned/blood ./verify` with the native OVMF
prerequisites from the parent fixture. This uses an emulated VGA adapter and
the existing firmware identity mapping. It is not a native GPU driver,
general MMIO mapping, support for physical hardware, window manager, or
complete desktop. No firmware protocol calls after ExitBootServices and no
real disks. The separate proof retains the existing conservative scalar
bridge policy rather than changing the kernel boot ABI.
