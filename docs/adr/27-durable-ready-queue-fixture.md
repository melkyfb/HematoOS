# Durable ready-queue reference

Seal a private two-ticket FIFO with queue identity, revision and CRC.
Commit binds exactly the successor revision and checksum. Recovery first
validates the durable old page, retains it without a commit, and otherwise
requires an adjacent valid successor representing one append or removal.
It rejects replacement, reordering, corruption and replay gaps.

The independent file fixture fsyncs synthetic metadata and opens a fresh
Blood verifier for each crash/corruption case. No service is executed
during recovery: the real supervisor must fence workers, reconcile its
task store, verify each exact ticket, route, approval and lease, and
durably serialize task/queue changes before invoking effects. This is
not authenticated storage, a production job store or crash-atomic
coordination with external systems.
