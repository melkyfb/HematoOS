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

The expanded scene paints a 32 by 24 rectangle containing two overlapping
opaque window rectangles, counts visible pixels by layer and requires direct
readback for all 768 writes. Hosted tests exercise clipped hit testing and
synthetic button-down focus. This is not an input device driver or desktop
session; no keyboard/mouse event is acquired from hardware.

The window-manager proof additionally uses the same state transitions as the
PS/2 pointer fixture: initial stacking, a captured title drag, and a click
raising the second window. It draws three complete 256x192 frames (4x scale)
with distinct bodies, borders and active/inactive title bars. Each of the
147456 physical pixel writes must read back successfully; background is
redrawn to erase old window positions. The fixture synthesizes its clicks,
not live PS/2 input within UEFI, and does not yet run a persistent session.

## Combined input/display proof

The same OVMF boot now initializes the i8042 polling path after firmware
exit. A narrow phase-gated bridge accesses only the two controller ports.
QMP sends actual PS/2 motion/button events. Blood parses packets, updates
focus/capture/drag, redraws the complete 256x192 scene and cursor, and requires
pixel readback before each milestone. The harness additionally captures
three actual QEMU scanout screenshots and checks independent RGB samples
for the initial, dragged, and restacked scenes. This is an isolated scripted
session, not a persistent desktop, keyboard input integration or GPU driver.

## Interactive demo and damage redraw

The default scripted proof continues to check actual QMP pixels. A second
boot opts into a persistent polling demo with a debug-port selector and
exercises movement beyond the old final marker. On input, compare the old
and new logical colors including the cursor and repaint only changed cells,
with direct readback. No compositor state is read from untrusted pixels.
The CI build exports a verified EFI tree, screenshots, manifest and local
launcher as `hematoos-uefi-desktop-demo`. See [demo instructions](DESKTOP-DEMO.md).
