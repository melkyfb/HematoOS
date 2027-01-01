# ADR-12 — Experimental scalar Blood UEFI application bridge

Status: proposed for maintainer review. Gates: G0.1 and G0.2.

## Decision and limits

Test a narrowly scoped EFI application using the pinned compiler's scalar
freestanding IR. Retarget the inspected IR to x64 COFF with LLVM, link PE32+
with LLD, and use a small Microsoft x64 assembly boundary for firmware calls.
Blood validates live memory-map shape using the existing `core.boot` predicate
both before and after the firmware exit. The bridge obtains the map in fixed
image-owned storage, uses its key, retries EFI_INVALID_PARAMETER at most twice,
and switches to a private stack after successful ExitBootServices. No general
firmware FFI or host runtime is permitted. A distinct post-exit diagnostic proves
the application continued executing Blood code.

This is a proposed proof of concept, not the Blood compiler's supported PE target,
a complete map descriptor parser, a kernel loader, or a supported hardware boot
mode. No existing boot ABI or disk format changes. The test uses only OVMF in a
disposable QEMU VM. Do not install it to physical disks. OVMF and QEMU versions
and firmware hashes are logged; exact firmware builds remain to be pinned.

## Why not simply reuse the ELF linker?

ELF and PE32+ have different object formats, relocation handling and ABIs.
A scalar, no-pointer bridge is deliberately narrower than a compiler target.
The existing ELF target remains unchanged. A full compiler PE32+ target and
validated BootInfo handoff must be designed and reviewed separately.

## Evidence required

Inspect the no-import EFI subsystem and base relocation, verify image relocation
at entry, and require the exact `UEBS` output after ExitBootServices and a second
Blood execution in OVMF. Fail closed on unsupported IR/firmware status. The
bounded retry path is implemented but is not demonstrated by the happy-path test.
Revert the isolated UEFI fixture if it regresses verification. See official
[UEFI system table](https://uefi.org/specs/UEFI/2.10/04_EFI_System_Table.html)
and [Boot Services](https://uefi.org/specs/UEFI/2.10/07_Services_Boot_Services.html).
