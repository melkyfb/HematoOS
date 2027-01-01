# ADR-06 implementation proposal for the native prototype

Proposed for maintainer review on 2027-01-01. Owners are the HematoOS
maintainers. Related decisions include ADR-01, ADR-02, ADR-04 and ADR-07.

## Context and decision

The first ELF demonstration grew into a BIOS loader, kernel, device
drivers and diagnostic shell. Keeping them in the compiler branch made
target regression tests depend on a specific operating system.
Keep the toolchain independent and import the existing experiment under
platform/native/x86_64. Preserve its relative paths to avoid changing
the machine ABI or disk layout during migration. Pin the compiler by SHA.

The fork provides typed IR, ELF linking and generic startup. The native
profile supplies its own linker driver on PATH for the kernel and user
programs. The profile owns its assembly, startup ABI, interrupt handlers,
user syscall stubs and test images. Future changes to these interfaces
require review. No frozen contract changes in this migration.

## Scope and risks

The agent-first product direction remains unchanged. Milo is the default
replaceable agent. The kernel executes deterministic operations. The
HemoShell prototype serves diagnostics and compatibility. FAT32 is a
disposable fixture. HemoFS and its crash-recovery tests remain future work.

Treat every program and image as trusted input inside an isolated QEMU
guest. Do not pass through devices, real disks, credentials or user data.
The kernel does not implement HemoGuard or isolate a malicious workload.

## Evidence and reversal

See the [source inventory and reproduction steps](../../platform/native/x86_64/README.md).
Require the pinned toolchain and both QEMU suites before considering
promotion. A failed gate keeps this experiment isolated. To reverse the
import, revert its commits through review and retain the two Blood
checkpoint branches. Do not rewrite either history.
