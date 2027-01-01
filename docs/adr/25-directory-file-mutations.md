# Directory file mutation planning

The validated reference directory supports creation, unlink and rename
of a regular-file reference. Exact directory and object generations prevent
stale updates, a full directory refuses creation, name collisions never
overwrite, and unlink compacts the bounded page. Renaming leaves object
identity/generation unchanged. No directory subtree, cross-parent move,
hardlinks or implicit overwrite is supported.

Produce candidate fields from the old validated page and expected revision;
the caller must authorize the operation and persist the exact successor via
the separate directory WAL/commit fixture. Unlink does not release data
blocks; durable object/extent reconciliation and ACLs remain open. Tests
exercise collision, exhaustion, stale references, compaction and committed
versus uncommitted visibility.
