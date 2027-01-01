# 07 — HemoKernel, boot, toolchain, and hardware

## Native experiment

The [pinned fork and QEMU tests](../platform/native/x86_64/README.md) cover a limited ELF64 and legacy BIOS path. UEFI, PE32+, the full G0 ABI matrix and hardware validation remain open. The following requirements describe the proposed platform.

## Mandatory feasibility gate

Blood 0.0.28 supports hosted compilation and freestanding WebAssembly; the target documentation consulted does not list UEFI or x86_64-unknown-none. Upstream issue #8832 proposes improvements for freestanding/real-time systems, ABI, volatile memory, and code generation control. It was in the backlog when consulted on 2026-12-31. Describe this as a **blocker**, not delivered functionality.

Pin the compiler commit, Clang/LLVM, LLD, OVMF, QEMU, CPU profile, checksums, and SDK version. The compiler fork remains separate from the monorepo; upstream contributions must not silently change the dependency.

### G0.1 — Toolchain and ABI

Demonstrate PE32+ UEFI and ELF64 bare-metal targets, custom entrypoints, control over sections/linker scripts and relocations, aligned struct layouts, Microsoft x64 and kernel-adjusted SysV calls, no red zone, SIMD/FPU policy, privileged intrinsics, exact-width volatile accesses, atomics/fences, and MMIO. Minimal runtime: memory copying/zeroing, panic without heap allocation, explicit allocator; libc, host TLS, Linux syscalls, and hosted unwinding are not allowed. Test in optimized mode; inspect disassembly/imports/symbols/relocations. Generated tools and intrinsics do not violate the goal of original code in Blood.

### G0.2 — Boot

```mermaid
flowchart TD
  F["UEFI / OVMF"] --> L["BOOTX64.EFI on the FAT32 ESP"]
  L --> B["ELF + BootInfo validation"]
  B --> E["GetMemoryMap / ExitBootServices"]
  E --> K["Kernel entry: controlled stack and interrupts"]
  K --> S["Serial / build ID / panic"]
  S --> M["GDT / IDT / PMM / VMM"]
  M --> I["Init + shell"]
```

Versioned BootInfo: magic, size, memory/count/stride/version, reserved ranges, modules, physical framebuffer + pitch/dimensions/format, RSDP, and entropy source if available. Validate ELF segments, alignment, overflow, overlaps, permissions, and entrypoint; reserve the stack, loader and kernel pages, and init bundle. Obtain the final map and key when everything is ready, handling retries according to the UEFI specification. Never call Boot Services after success. GOP may be absent; emergency serial remains available. FAT32 ESP for interoperability, not HemoFS.

### UEFI validation groundwork

The `core.boot` package provides allocation-free checks for version-one
memory-map descriptor stride/count, physical page extents, offset-table
bounds, strict kernel load-segment permissions, executable entry ranges
and overlapping extents. The checks are exercised by the hosted Core
fixture. They do not parse firmware memory, build PE32+, call firmware
services, or load a kernel. The 4096-descriptor cap is an experimental
resource limit, not a UEFI specification limit. Reference:
[UEFI 2.10 Boot Services](https://uefi.org/specs/UEFI/2.10/07_Services_Boot_Services.html).

The pinned Blood fork's native path emits ELF64; the hosted Windows COFF
profile is not a freestanding EFI ABI. G0.1 still requires the independent
Blood PE32+/Microsoft-x64 backend or an explicitly reviewed bootstrap
bridge, and G0.2 requires OVMF evidence after ExitBootServices. Do not use
firmware-owned RAM or make a production boot image based on these
predicates alone. The final loader must validate descriptor types,
attributes, reserved extents, ELF headers and full segment layout before
allocation/copy, use the firmware-provided memory-map stride and current
key, and retry an invalidated key under the UEFI contract.

### CPU, memory, and scheduler

Configure GDT, TSS, IST for critical exceptions, IDT, normalized frames, distinct exceptions and IRQs, APIC/MADT, calibrated timer, and monotonicity. Initially one CPU; return via IRETQ, with no fast syscall until the contract is validated. Check CPUID NX/APIC/SMEP/SMAP/XSAVE; prohibit unexpected SIMD use while context handling is not correct. Bitmap PMM and 4 KiB pages; reserve UEFI/ACPI/MMIO/framebuffer and allocator areas; zero user frames. Initially four-level VMM, canonical addresses, per-process address spaces, guard pages, W^X, NX, CR0.WP, TLB invalidation. OOM policy and fault recovery; do not free frames pinned for DMA. Later buddy, slab, COW, SMP, IPIs, and shootdown.

Process: ID+generation, credentials, address space, handles, threads; thread states NEW/READY/RUNNING/BLOCKED/ZOMBIE/DEAD; proposed round-robin scheduler with a 5 ms quantum; atomic changes to state and queue. Context switching, CR3/RSP0, registers, and flags. The wait queue checks a condition under a lock; no allocation/blocking in IRQ context except from an explicit pool. Later SMP requires locks, ordering, race handling, and tests.

### Syscalls / IPC

Versioned native ABI with bounded args, size/version/endianness/padding; copyin/copyout with recoverable page fault. Proposed syscall IDs: exit/yield/spawn/wait; vm_map/unmap/protect/shm; endpoint send/recv/reply/close; clock/sleep/log. Do not freeze IDs before validation. Handles: index+generation, type, rights, owner; atomic attenuated transfer; bounded queues, backpressure, timeout, peer death, and quotas. Explicitly mapped shared memory, never kernel pointers to users. Verify cross-process access, revocation, overflow, and races.

### Drivers and hardware

First platform: QEMU q35 + pinned x86-64 OVMF version, 1 vCPU, 2 GiB RAM, serial, disposable virtual disk, networking initially disabled. PCIe ACPI MCFG/ECAM, BARs, interrupts, and bus mastering only after validating and configuring DMA. Drivers have discovered, bound, started, suspended, removed, and failed states; pin/drain/revocation lifecycle. DMA alignment, mask, direction/pinning, coherent memory, IOMMU when available; without an IOMMU, do not assume isolation.

- Block: VirtIO-blk before NVMe/AHCI/USB. Read/write/flush with LBA bounds and overflow checks; dirty cache/eviction, FUA/flush when supported; measure simulated failures. GPT CRC, 512/4096-byte sectors; never manipulate an unknown disk.
- Input: PS/2 initially, make/break scan codes, layouts and repeat, queue; USB xHCI (rings, descriptors, hubs, limits) and HID later. Mouse, touch, and hotplug follow the driver lifecycle.
- Video: 2D GOP with pitch/format and backbuffer; VirtIO-gpu with resources/scanout/fences; EDID/HDMI/DP and real acceleration later. Do not promise a universal driver.
- Network: VirtIO-net, Ethernet/ARP/IP/UDP/DHCP/DNS, and TCP later; default-deny firewall, RX/TX quotas. Wi-Fi/audited TLS afterward.
- Audio: VirtIO-snd after IPC; user-space PCM mixer, silence on underrun; Intel HDA hardware later; capture with authorization.
- Power: RTC/ACPI, watchdog, thermal management; shutdown after flush. Do not issue commands to unknown devices by trial and error.

Physical hardware only after security and I/O gates. The VM image never uses the host's physical disk. Reproducible TCG mode for CI; optional KVM for development. Do not offer installation on a personal laptop until the kernel and storage gates have been approved.
