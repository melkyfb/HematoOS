# Native HemoFS journal write fixture

Three reserved sectors in a private raw IDE-slave image contain an immutable old index node, a redo node and an independent commit record. Blood validates the old node before writing. Each write uses the existing ATA PIO driver with FLUSH CACHE completion. A separate boot publishes the commit only after validating the persisted redo. Recovery uses the same HemoFS indexblock checksum and commit rules as the hosted fixtures.

The verifier boots fresh disposable QEMU guests at every ordered stage, checks exact diagnostic bytes and independently verifies every sector on the host. It rejects repeat writes to the committed image and corrupted redo/commit copies. This is an ordered clean-restart fixture, not a simulated sudden physical power loss or a guarantee about drive cache persistence.

Only the generated temporary disk is written. This is deliberately ATA until the separate VirtIO read experiment is validated; no general device discovery, formatting, checkpoint/reclaim, multi-writer filesystem or real hardware support.
