# ADR-31: Private native HemoFS text-log experiment

Status: Proposed, bounded integration checkpoint (not a stable format).
Date: 2027-01-02.
Owners: HematoOS native and storage maintainers.

## Context

The portable HemoFS model defines the eventual volume, B-tree and journal
direction (ADR-04). The BIOS guest currently operates on a disposable FAT32
volume. A real cold-reboot transaction experiment is needed before claiming
native storage persistence, without changing the FAT32 BPB or user ABI.

## Options and decision

Keep only the portable model (insufficient native evidence), replace FAT32
immediately (too large a change), or add a separate private bounded extent.
Choose the third. The diagnostic disk is exactly 131089 sectors of 512 bytes;
the last 17 sectors are experimental only. The header is followed by eight
append-only redo/commit pairs, for one named file with up to 64 ASCII bytes
per version. No real device or existing volume is supported. Only the idle
kernel shell accesses the extent; no user syscall receives disk authority.

A redo is flushed before its binding commit, with a CRC of each record. A
nonzero uncommitted tail retains previous data read-only; bad headers,
noncontiguous commits or inconsistent CRCs fail closed. Writes are refused
after a torn tail or exhaustion. The CRC is accidental-corruption detection,
not cryptographic authentication, and QEMU tests do not prove every power-loss
behavior of physical storage. No B-tree, allocator, general recovery, format
migration or stable HemoFS ABI is asserted.

## Verification and reversal

Native CI exercises real QEMU keyboard commands, cold reboot, torn redo and
corrupt commit on separate private images, and verifies recovery does not mutate
either fault image. Artifact packaging includes the trial extent while keeping
FAT32 valid. Evidence is the PR's native and artifact workflows. A regression
in FAT32, process isolation or read-only recovery blocks merge. Reverse by
removing the experimental extent and mount; existing FAT32 diagnostic images
remain independent. Any stable on-disk format needs a reviewed ADR and
broader recovery/security tests.
