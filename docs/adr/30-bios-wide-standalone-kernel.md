# ADR-30 — Bounded wide standalone BIOS kernel staging

Date: 2027-01-02  
Status: Proposed research-only loader extension; validation pending.

## Context

Combining the E820 physical allocator, supervisor paging, heap and process
services produced a shell ELF larger than the legacy 49152-byte staging
limit. The split kernel/user profile must retain its existing addresses and
size contract. Do not remove the packager size and segment checks.

## Decision

For standalone kernels only, select a 127-sector EDD read (65024 bytes) when
the existing 96-sector (49152-byte) limit is exceeded. The read starts at
physical 0x10000 and finishes below 0x20000, staying within a single 64 KiB
transfer window. Preserve the prior 121-sector split profile, embedded user
length, user ELF limits, segment validation and load addresses. The wide
standalone profile clears the inherited user length after consuming the
kernel segments. It never carries an embedded user image.

Alternatives: discard debugging symbols (may not accommodate future loadable
code), remove bounded size validation (unsafe), or implement a multi-read
loader (more complexity than this checkpoint requires). The latter is
appropriate when loaded segments exceed the new bound.

## Tests and limitations

Relocate the actual RX segment beyond byte 49152, zero the old bytes and boot
the result under SeaBIOS/QEMU. Reject 65025-byte standalone images and wide
images passed with an embedded user. Keep all prior loader and process tests.
The integrated shell tests run early and must still pass, along with the
independent suites. The trusted packager is not a secure boot chain. Real
firmware/hardware behavior, a general filesystem, and production security
remain unverified. Revert to the old standalone limit if the wide profile
cannot preserve those invariants; adopt a reviewed multi-stage loader
instead of allowing the DMA window to overflow.

Owner: HematoOS native platform maintainers. Evidence: PR #94 CI and local
assembler/packager checks; do not promote the proposal until they pass.
