# Experimental UEFI smoke

Run `BLOOD_SOURCE=/path/to/pinned/blood ./verify` with Blood 0.0.28,
LLVM/Clang/LLD 23, QEMU and OVMF. The isolated PE32+ application reserves four
pages with AllocatePages as EfiLoaderData, clears them before the final map,
and checks that exactly one non-runtime LoaderData descriptor contains the
whole stack, without aliases from other descriptors. After ExitBootServices,
it switches to that allocation, runs Blood again and checks the bottom canary.
The exact diagnostic marker remains `UEBS`. No firmware calls follow exit.

The application does not load a kernel ELF, create new page tables, implement a
guard page or reclaim RAM. The stack canary is only a diagnostic. The allocation
is not freed because the disposable guest halts. No real ESP is used.
See [ADR-12](../../../../docs/adr/12-uefi-scalar-bridge.md) for the scalar ABI.
