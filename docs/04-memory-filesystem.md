# 04 — HemoMemory and HemoFS

## Separation between files and context

A file exists independently of the agent. HemoFS is the source of truth for bytes and filesystem metadata. HemoMemory is a derived context and relationship index. Search can use text, embeddings, and graphs, but never replaces ACLs, content hashes, or version identification.

Each Artifact has a stable object_id, volume UUID, version, current path, hash, type, owner, ACL, provenance, date, optional project, and retention policy. Moves/renames preserve identity; copying creates a new ID linked to the source. Archived versions are explicit (do not assume every overwrite preserves unlimited history).

## Named volumes

Canonical English default examples: `vol://System/Apps/Editor`, `vol://Personal/Documents`, `vol://Work/Projects`. Optional localized volume/path aliases are allowed; for example, `vol://Sistema/Apps/Editor`, `vol://Pessoal/Documentos`, `vol://Trabalho/Projetos`.

The visible alias resolves to a volume UUID per session/principal. It is not an internet URL, it is not a global security identifier, and it does not grant access. For durable references, use volume UUID + object_id + version. Relative paths respect the capability root and current directory. Do not allow escape via `..`, links, aliases, case-folding, or TOCTOU. Validate UTF-8 NFC components, byte limits, no NUL, /, or :; preserve case sensitivity initially; pin the Unicode version according to the specification. HemoShell may translate foreign syntax without changing security semantics.

## HemoMemory: data

- ArtifactRef, Version, Project, PersonRef, Event, ConversationRef, TaskRef, Source, AccessGrant, RetentionRule.
- Canonical relationship names (proposed): `created-in`, `belongs-to`, `version-of`, `mentioned-in`, `related-to`, `sent-in`. A localized display label must not change the semantic identifier.
- Each piece of evidence stores source, time, version, confidence, classification, and permission.
- Hybrid search: ACL filtering before retrieval, lexical + metadata + semantic search, reranking; no result from an unauthorized user/volume.
- Resolve "yesterday" using the user's time zone, "latest version" using the confirmed revision, and "that document" using evidence. Ask when relevant ambiguity exists.
- Incremental import, deduplication by hash and ID; filter secrets and excluded files.
- Deletion/revocation invalidates caches, vector indexes, and derived results. Provenance and audit references may retain only minimal IDs in accordance with policy.
- Future encrypted sync: per-device keys, revocation, explicit conflicts, tombstones, and retention. No implicit synchronization.

Catalogs, events, and indexes can use a transactional KV store or portable SQL library; bsqlite is a research candidate, not a boot dependency. Embeddings can be rebuilt. Do not store credentials in the context database or send classified data to remote models without permission.

## HemoFS: experimental disk format

**Decision v0.2:** replace the v0.1 copy-on-write metadata design with B-Tree and Write-Ahead Logging (WAL). The format is not frozen. Initially use 4096-byte logical blocks; treat physical sectors and atomic write size as device properties, not assumptions.

```mermaid
flowchart TB
  S["Redundant superblocks / version"] --> J["Circular WAL journal"]
  S --> T["Object B-Tree"]
  S --> D["Directory B-Tree"]
  S --> F["Free block map / extents"]
  T --> E["Data extents"]
  J --> T
  J --> D
  J --> F
```

Preliminary layout: reserved block; physically separated A/B superblocks according to granularity and alignment; WAL arena with checksums and sequence; object, directory, and extent trees and free-space map. Each volume contains a UUID, version, generation, compatibility flags, structure sizes and addresses, WAL position, and checksum. Fields, offsets, endianness, and limits will become normative only after recovery has been demonstrated. CRC detects accidental corruption; it does not provide authentication.

### Transaction model and guarantees

First edition: metadata WAL with ordered mode for data. Acknowledged writes must have explicit semantics:

1. Reserve space for the log, metadata, and data before starting.
2. Write new data blocks; for atomically visible replacement, do not overwrite the previous version in place; use new temporary extents or full data journaling.
3. Flush data.
4. Append metadata redo records with txid, sequence, size, and CRC; append the commit record.
5. Flush the WAL; only then acknowledge transaction durability. Apply metadata pages in the home area; checkpoint after persistence.
6. Release space only when the previous version is no longer needed. Do not reuse log regions before a verified checkpoint.

Uncommitted metadata must never leak into home pages before the necessary log has been persisted. Metadata WAL with in-place writes **does not** guarantee atomicity of the entire file contents; distinguish write, fsync, atomic replace, and crash consistency. Durable versions and snapshots must reserve referenced blocks. Without reliable flush support, mount read-only or explicitly signal the lack of durability.

### Recovery and tests

Validate both superblocks, the journal, and checksums; apply only committed transactions in the correct order and idempotently. Recovery makes the index queryable only after reconciling the free map and trees. Handle journal wraparound, sequence, ENOSPC, torn sectors, duplicate replay, cyclic links, overlaps, and I/O errors. Offline repair: copy before modifying; never select a physical disk automatically.

### Independent development

- Implement a B-Tree and WAL library in Blood against a simulated block device, using synthetic data images.
- Property tests and comparison with an in-memory map/directory model.
- Inject failures at every write/flush/checkpoint, restart, and verify: acknowledged transactions survive, incomplete transactions are not published, and no reference points to free space.
- Maintain `format`, `check`, `recover`, `export`, and `snapshot` operations only after a specific contract is defined. The proposed canonical English HemoShell commands are `volume format`, `volume check`, `volume recover`, `volume export`, and `volume snapshot`; localized aliases such as `formatar`, `verificar`, `recuperar`, and `exportar` are optional and never canonical. Destructive operations require an explicit object, backup, and confirmation. See [HemoShell](06-shell-connect-desktop.md) for the language and translation policy.
- Integrate into the kernel only after VirtIO-blk devices and IPC are reliable.
