# HemoFS index reference fixture

The existing ordered WAL and five-block crash model now have a separate
degree-four B-tree key fixture. Each scalar node carries up to seven sorted
nonzero byte keys; insertion is idempotent, a full node splits into two
three-key children and a promoted median, and the two-level model validates
key partitions and plans where a further split is required.

Run `components/verify` for hosted tests. These packed keys are only synthetic
test values, not the eventual HemoFS metadata encoding. This fixture does
not contain values, allocate blocks or support recursive trees, deletion,
persistence or actual volume I/O. A real block-backed index must introduce
a reviewed format, bounded node references, checksums and WAL integration.

## File-backed replacement fixture

`indexblock.blood` binds ordered keys, block ID and generation to a CRC-32.
A separate commit tag binds the replacement checksum; a missing commit
retains the previous node, while a corrupt committed record fails closed.
`verify-index-image` writes and fsyncs synthetic JSON records and reopens each
in a fresh hosted Blood verifier. The Python harness only transports fixture
bytes and provides an independent CRC oracle. This is not a real volume,
block device, recursive index, on-disk ABI, power-failure simulation or
authenticated journal. The format is private to the fixture.

## File-backed directory page fixture

A two-entry directory binds case-sensitive short ASCII names to typed object
IDs and generations. It rejects separators, dot traversal, NUL holes,
duplicate names and object aliases, and direct self-reference. Separate CRC
domains bind the parent, page generation, payload and successor commit.
The file-backed harness writes and fsyncs records, then opens each in a new
Blood verifier. This is a reference fixture, not a mounted directory tree;
recursive cycle checks, Unicode NFC, permissions, longer names and the real
block-backed index remain open.

File mutation replay additionally recomputes the exact candidate from the recorded create/unlink/rename intent. A structurally valid committed directory with unrelated edits is refused; this is still a reference model, not an authenticated journal or mounted filesystem.
