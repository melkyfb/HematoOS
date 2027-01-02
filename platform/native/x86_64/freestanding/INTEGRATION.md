# Integrated BIOS kernel: first checkpoint

The diagnostic shell now uses a common bootstrap initialization routine
instead of initializing the process pool alone. In order: validate the
BIOS/E820 handoff, require supervisor write protection and NX, mask the PIC,
initialize the dynamic frame allocator and supervisor page window, initialize
and exercise the heap, then initialize the process pool and process table.
Only successful initialization publishes `Kernel ready` and the shell prompt.

The assembly entry still handles GDT/TSS/IDT and CPU mode. The existing
`blood_entry` worker reentry is deliberately checked before bootstrap
initialization; the worker never reinitializes global memory or the PIC.
All owners are serialized on the BIOS boot CPU. The heap is not present in
the user CR3 roots. No heap access is permitted on the worker/user root.

The retired BIOS ELF buffer at 0x10000..0x18000 is the allocator cache;
the staged user ELF begins at 0x19000 (size at 0x18ff8). The process pool,
anonymous backing, console and FAT scratch ranges remain below 4 MiB,
outside the physical allocator's eligible RAM. The new kernel heap is
a supervisor-only, NX virtual window at 6..8 MiB. These are prototype
reservations, not a general physical memory manager.

The existing QEMU keyboard and reboot tests now require the boot marker
before interacting with the shell. The heap probe is a real write/release/
zero-on-reuse check, not a marker selected through the debug port.
The firmware path remains BIOS only; UEFI and full kernel W^X remain
separate work. The shell still uses the temporary FAT32 data volume.

## Bounded standalone boot image

The original standalone BIOS profiles read 96 or 127 sectors at physical
0x10000. A larger standalone shell may now use up to 192 sectors
(98304 bytes) in three 64-sector transfers: physical 0x10000..0x17fff,
0x18000..0x1ffff and 0x20000..0x27fff. Each transfer stays inside its
physical 64 KiB DMA window and below the EDD count limit. The staging area
ends before the FAT scratch at 0x28000, is disjoint from the E820 map and
boot stack, and contains no ELF load destination (2–4 MiB). The builder
still validates the two segments and file bounds before packaging.
The loader checks each EDD result and transfer count before continuing.
The tight EDU profile remains capped at 65024 bytes; the ordinary
96-sector and 121-sector split-user profiles are unchanged.
Embedded user payloads still require a kernel at most 49152 bytes and a
user ELF at most 12288 bytes. The bootloader consumes all kernel segments
before reclaiming the staging buffer. The wide profile clears the old user
length just like the existing large standalone profile; it never relocates
a user payload. This is a private diagnostic loader extension, not a new
public disk format or an unbounded loader. The test relocates real RX bytes
above the previous 48 KiB boundary and to the last bytes of the third
transfer, and tests standalone, EDU and split size refusals.

## Process isolation checkpoint

The diagnostic distribution also includes a synthetic `FAULT.ELF` test.
It reads the kernel-only heap virtual address and must receive a page fault.
The shell reports `fault 14` (not a normal exit) and reaps the process;
the existing independently prepared answer process must subsequently exit 17.
The same fault is exercised in a background job, then the shell runs another
normal program. This proves recovery on this limited BIOS process ABI, not
arbitrary process preemption or production isolation. The fixture contains
only a deliberate fault and is assembled with the existing user linker script.

## HemoFS mounted text-log checkpoint

A dedicated 17-sector append-only HemoFS trial extent starts at LBA 131072
(outside the FAT32 BPB logical volume). `volume --hemo` initializes a
versioned header and eight empty redo/commit pairs. `cd /hemo`, `ls`,
`put NAME TEXT` and `cat NAME` access one short regular file (up to eight
committed versions, max 64 ASCII bytes). The owner is the idle kernel shell;
there is no direct process syscall access to this extent yet. FAT32 remains
for loading programs and files under /disk. Do not use with real data.

Every committed pair binds its sequence and CRC to the exact redo. The
ATA driver flushes each sector before publication. After a cold reboot,
a nonzero uncommitted tail retains the last committed record read-only;
inconsistent commits, gaps, unknown headers and corrupt checksums deny mount.
No transaction reuse, allocator, B-tree, multi-file namespace, authenticity,
or general fsck is promised. The new native format is a trial text log, not
the eventual HemoFS on-disk ABI; the existing portable HemoFS fixture
remains the reference for metadata intent and tree design.

## Integrated QCOW2 distribution checkpoint

The disposable BIOS artifact contains a kernel boot QCOW2 and a separate
FAT32/HemoFS data QCOW2. Both must remain standalone and byte-equivalent
to their original raw disk extents. The builder runs the existing keyboard,
process-fault and persistence regression using private QCOW2 copies, then
cold-boots the same copies and checks that both pristine distributable
images remain unchanged. The raw recovery/fault matrix remains independent.

`run-vm` verifies the package manifest, checks the two image types, disables
networking and defaults to snapshot mode. Explicit private persistent copies
can be resumed without replacing the original package. This remains a
legacy BIOS diagnostic guest, not an installer, UEFI image, full desktop,
production security boundary or supported physical hardware target.

## Integrated HemoDesktop graphical checkpoint

The idle BIOS shell can enter the shared HemoDesktop scene through `desktop`.
The build stages the canonical portable component in a private compiler
workspace rather than duplicating its window-state logic. The VGA adapter
programs QEMU's legacy 320x200 indexed mode and draws the two deterministic
windows in a bounded 256x192 region. It checks tile readback. The shared
native PS/2 controller now drives a bounded white pointer, title-bar capture,
release, keyboard focus and minimize/restore. F or Tab cycles focus, M minimizes
the focused window, R restores both, and Q halts the guest; restart the VM
for the text shell.

The separate keyboard test refuses desktop entry while an unreaped
background job owns the worker, then uses actual QEMU input and independent
scanout color samples for both z-orders, pointer position, exposed background,
minimized and restored windows. Keyboard shortcuts cannot steal a drag. Raw
and QCOW2 guest paths exercise
the same implementation. The raw disk hash must not change across the
session. This is one-way, kernel-owned graphics in the disposable BIOS VM,
not a general graphics driver, client application isolation, USB or absolute
pointer support, UEFI integration, or a production desktop. Malformed PS/2
packets cannot move the scene; a controller byte error stops the session.

## Local HemoGuard proposal boundary checkpoint

The idle kernel shell exposes a single synthetic `guard` task. Its record,
seal, registry, queue, approval revision and bounded effect word occupy
0x2a800..0x2a830, disjoint from the text-log scratch and initialized only
on bootstrap. The private state is volatile; cold boot destroys approval,
not reconstructs it. A fixed local substitute for a validated Milo proposal
can only reach PENDING. Only an explicit `guard approve` command binds the
fixed action and READY revision. Dispatch separately requires the scoped
grant, approval, exact queue/registry ticket and synthetic lease. It publishes
RUNNING and consumes the ticket before changing one private RAM word, then
verifies readback and advances the receipt. Repeated, foreign, revoked or
unapproved requests are denied. There is no real model or external effect.

A dedicated Ring 3 fixture attempts to read the private broker record and
must fault 14; an independent process must still run. The keyboard test
checks the approval boundary, effect and replay refusal, cold boot reset,
revocation and unchanged disk bytes through the native and packaged paths.
No production authentication, real clock, durable fencing, agent process,
network, file action or hosted Milo JSON transport is claimed.
