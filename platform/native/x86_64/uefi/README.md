# Experimental UEFI smoke

Run `BLOOD_SOURCE=/path/to/pinned/blood ./verify` with Blood 0.0.28,
LLVM/Clang/LLD 23, QEMU and OVMF. It builds an isolated PE32+ EFI application
from inspected scalar Blood IR and a reviewed firmware boundary, then boots a
private synthetic FAT image. The expected marker is `UEBS` only after
ExitBootServices and Blood execution. No firmware call is permitted afterwards.

This is not a general UEFI target, a real HematoOS kernel boot, or a production
bootloader. It uses the existing map shape validation but does not parse
descriptors, establish the final address space, or load an external kernel ELF.
See [ADR-12](../../../../docs/adr/12-uefi-scalar-bridge.md) for boundaries.
