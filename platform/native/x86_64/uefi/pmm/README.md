# UEFI physical memory ownership smoke

Blood selects a conventional non-runtime 4 KiB page from the final firmware
map in a private 128 MiB QEMU guest above 4 MiB. It independently checks that
exactly one descriptor covers that page and vetoes all reserved/loader/runtime
overlaps. The bridge prohibits writes before ExitBootServices, misaligned
addresses, and duplicate claims. It writes/reads two canaries then zeroes and
checks all bytes in the claimed page; success emits PMM1. Hosted core tests
exercise the candidate boundaries.

This is a one-page proof on OVMF's existing mapping in a disposable guest.
It deliberately does not reclaim other memory types, implement a general PMM,
free pages, establish page tables or support physical machines.

The current test is PMM8X, extending PMM64 to a bounded dynamic table of eight extents. See [lifecycle milestones](LIFECYCLE.md) for the full 64-frame bounded allocator and aligned-run checks.
