# HemoGuard supervisor reference

The existing provider/revision, lease and authorization predicates now feed
a local supervisor record model. Every transition yields a new revision only
when the trusted policy checks match. The two-slot fixture selects adjacent
sealed snapshots and refuses inconsistent, missing or divergent records.
It deliberately blocks automatic recovery from a torn later slot rather than
allowing an old READY state to repeat a possibly completed effect.

After restart, fenced in-flight/verification/cancellation/retry-wait records
become UNKNOWN and require reconciliation; no record directly executes a task.
The synthetic complement is not authentication or a stable persistence format.
Actual transactional storage, durable writes, the trusted fencing/lease
mechanism, verified evidence, scheduler and real Milo AgentProvider remain
separate tasks. The opt-in protocol fixture is in
[`components/milo-adapter`](../milo-adapter/README.md).

Run `components/verify` for hosted test evidence.
