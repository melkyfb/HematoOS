# Automatic anonymous page selection

Private syscall 22 accepts a zero selector and chooses the first free
anonymous virtual slot (0x403000, then 0x405000). The existing explicit map
and unmap contracts remain unchanged. The kernel validates the active
PID generation, root, and both occupied PTEs before selection, scrubs
the reserved backing before publishing, and returns ENOSPC when both
slots are occupied. The middle guard remains unmapped.

The existing process probe executes the new fixture for two distinct
processes and a recycled PID slot, proving quota exhaustion, reuse and
zeroing, and peer preservation. This is dynamic placement in a bounded
two-page per-process pool, not a general mmap, physical frame allocator,
or frozen userspace ABI.
