# ADR-32: Integrated BIOS HemoDesktop graphics checkpoint

Status: Proposed, QEMU-only integration experiment.
Date: 2027-01-02.
Owners: HematoOS native and HemoDesktop maintainers.

## Context and decision

The existing standalone OVMF demo exercises the portable window model and
GOP scanout, but it does not run the integrated BIOS kernel. The small
distribution needs a genuine graphical session without claiming a complete
native graphics stack or changing the kernel boot ABI.

Choose a narrow, one-way VGA indexed graphics session in the idle BIOS
shell on QEMU standard VGA. Reuse the existing portable HemoDesktop window
state and renderer by building them in a disposable workspace with the
native shell. Do not duplicate the renderer or modify the developer's
checkout. Program the fixed standard mode timing, reserve access to the
mapped VGA aperture only to this kernel-owned session, refuse any device
other than the documented QEMU standard PCI VGA identity with active legacy
I/O and memory decoding, and validate every
tile coordinate. Mode settings are based on the documented VGA register
table at https://wiki.osdev.org/VGA_Hardware#Sample_Register_Settings. Device identity
is documented by https://www.qemu.org/docs/master/specs/standard-vga.html.

The user explicitly enters the session with `desktop`. A live or unreaped
background job blocks entry. F changes focus, Q halts the guest, and cold
restart returns to the normal text console. Do not use with physical
devices. There is no mode restoration, mouse, app process, accelerated GPU,
general MMIO grant or user framebuffer mapping in this checkpoint. The
separate UEFI GOP demonstration remains unchanged; a generic graphics
handoff, window clients and isolation require additional reviewed work.

## Tests and reversal

The native test sends real virtual keyboard events to the integrated kernel,
rejects entry before waiting for the background job, and checks sampled
scanout colors for both window stacking orders independently of debug
markers and tile readback. It hashes the raw data disk before and after.
The artifact builder repeats the graphical test using private QCOW2 copies
and verifies the pristine image hashes. Any failure blocks merge. Revert by
removing the desktop command and staged component build; the data image,
process ABI and BIOS loader limits remain unchanged.
