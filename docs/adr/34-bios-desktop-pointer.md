# ADR-34: Live pointer and window controls in the integrated BIOS desktop

Status: Proposed, QEMU-only integration experiment.
Date: 2027-01-02.
Owners: HematoOS native and HemoDesktop maintainers.

## Context and decision

ADR-32 integrates a graphical scene but the mouse and window management
were only demonstrated in separate native fixtures. Reuse the same
HemoDesktop pointer, window and visibility state machines, and move the
existing BIOS controller implementation to the native x86 package.
The standalone PS/2 fixture delegates to that implementation instead of
maintaining an independent driver. The integrated idle shell enters its
exclusive VGA session only after the bounded controller initialization.
Keyboard and mouse bytes remain source-separated; the controller's idle
result is distinct from damaged data. Reject damaged controller bytes by
ending the session, time out incomplete packets, discard malformed complete
pointer packets, and
clamp coordinates via the shared model. Handle only translated Set 1
make/break shortcuts and standard relative PS/2 packets. No IRQ routing,
USB, new ABI, on-disk format, or capability policy change is introduced.

The scene remains in kernel-owned bounded scalar state. Only the primary
button can raise or capture a title bar. F/Tab cycles keyboard focus, M
minimizes the focused window, R restores both and Q halts the guest. The
shared model refuses focus and visibility changes during a pointer
gesture. Compare previous and next logical tiles including the cursor;
repaint changed cells, validating the aperture coordinates and readback.
This does not grant client processes access to input or GPU memory.

## Verification and reversal

Exercise the actual QEMU controller over QMP in the integrated raw and
QCOW2 guest shells. Verify mouse movement, primary press, dragging,
release, restacking, keyboard focus, minimize and restore with
independent VGA screenshots, including exposed background and cursor.
Verify worker exclusion, ignore shortcuts during capture, preserve
the disk hash, and retain existing HemoGuard and HemoFS gates.
The independent PS/2 test continues exercising the shared controller.
The session is still exclusive and one-way; no physical hardware,
client application or general-purpose graphics/input support is claimed.
Revert the integration and controller extraction without modifying
existing user images or contracts.
