# Two-frame post-exit lifecycle experiment

The existing PMM smoke now selects two distinct page-aligned candidates in the final UEFI memory map, checks that each is covered exclusively by one conventional descriptor and keeps the loader stack excluded. The bridge reserves at most two slots within the existing 4–128 MiB identity-mapped test window.

After successful ExitBootServices, each claim writes diagnostic endpoint canaries and zeroes and reads back all 512 64-bit words. The Blood test verifies separate first-word markers, rejects duplicate and unaligned requests, releases one page only after full scrubbing, verifies the other page remains unchanged, reclaims the released page, and releases both. The fixed-word accessors deny access before exit or when the page is not owned. The smoke succeeds only on the exact PMM2 debug marker.

Run the existing executable `verify` script with the pinned Blood checkout and QEMU/OVMF dependencies described by the repository.

This is a two-slot boot-time proof, not a general allocator. It does not yet establish CPU page-table permissions, protection from DMA, concurrent allocation, frame reclamation from other descriptor types, or support for real hardware. The Blood policy, not the bridge, validates candidate ownership against the firmware map. A failed scrub pins the slot and fails the boot smoke.
