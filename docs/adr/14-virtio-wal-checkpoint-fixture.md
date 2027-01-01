# ADR-14 — Two home copies in the private VirtIO WAL fixture

Status: proposed for maintainer review, 2027-01-01. Owners: HematoOS maintainers. Gate G3A.

Keeping the WAL forever preserves recovery but prevents even experimental log retirement. Updating LBA 0 in place would lose the immutable baseline on a torn write. The second home copy preserves the baseline and allows bounded checkpoint testing.

The fixed synthetic image reserves LBA 0 for immutable generation 1, 1 for generation 2 redo, 2 for its commit, and 3 for an initially empty generation 2 checkpoint. All records are existing little-endian CRC records with exact zero padding. No production on-disk format is defined.

Allow OUT on LBA 3 only in this writable fixture, with exact LBA-to-bounce-source bounds. Checkpoint only after validating committed redo, require OUT plus FLUSH and an independent IN/readback. In separate operations, retire commit then redo; revalidate the checkpoint before each removal and read back the resulting zero sector. Never overwrite LBA 0 or recycle log records for another transaction. Recovery accepts a valid checkpoint or committed redo; a nonzero invalid checkpoint without valid committed redo fails closed. An entirely erased checkpoint is indistinguishable from initial absence after log retirement; redundancy and sequence-protected superblocks are still required.

Verification: the existing VirtIO smoke checks exact raw sectors, rejects premature cleanup, reboots after each transition, checks the damaged home fallback and denies cleanup, and verifies the fully retired corrupt-home failure. Shell and Python syntax checked locally; QEMU evidence pending.

This tests clean QEMU restart boundaries and corrupt copies, not arbitrary power-loss atomicity or adversarial integrity (CRC is not authentication). A partially torn cleanup cannot promote a replacement that was never checkpointed by the trusted writer. No physical devices, general HemoFS mount or real data. Revert the isolated fixture to restore the prior three-sector profile.
