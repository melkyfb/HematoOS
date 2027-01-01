# Guarded user process stack

Move the actual ring-3 process stack to the single RW/NX page at
0x407000 and initialize RSP at 0x408000 (exclusive end). The old stack
PTE at 0x401000 is absent. Keep 0x406000 and 0x408000 unmapped; the
anonymous ABI still uses 0x403000 and 0x405000 with its own middle guard.
Validate exact page-table construction before activation and limit SYSRET
to the new stack bounds. The separate fixed-root diagnostics keep their
original layout.

The native fault fixture executes a push below the stack and a write
above it, checks page-fault CR2, restores kernel CR3, reaps/scrubs the
faulted process, runs its peer and reuses the retired slot. NX execution
on the actual stack remains tested. No automatic stack expansion,
per-thread stacks or production kernel stack guard is claimed.
