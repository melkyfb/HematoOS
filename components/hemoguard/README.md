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

## Native service registry fixture

The supervisor-owned registry exposes two fixed services with exact typed
selectors and nonwrapping registration generations. Duplicate installation,
wrong or stale tickets, disabled slots and exhaustion are denied; reinstalling
a service issues a distinct ticket. Registration is trusted lifecycle state,
not an operation exposed to a requester. A valid ticket never confers rights:
the same independent scoped grant, provider, expiry and approval check must
pass immediately before dispatch.

Run `components/verify-native` for the native ELF/QEMU proof. It reads or
writes a fixed private RAM word and tests that rejected dispatch leaves that
word unchanged. This does not yet implement dynamic service code, concurrent
registry mutation, persisted fencing, process isolation for service execution,
or a real Milo connection.

## Supervised ready queue

A serialized two-entry queue binds task identity and READY revision. Dispatch
requires the exact head, sealed snapshot, current service ticket, scoped route
and live worker lease. Cancellation and consumption remove only exact entries.
The native smoke executes a read route and a separately approved write route
against different fixed private words, rejects stale state, revocation, wrong
scope, approval/lease failure and replay. This is not a persisted job queue,
concurrent scheduler or address-space isolation of plugin code.

## Recovery history and stale tickets

Adjacent sealed snapshots must also describe a structurally possible state
transition, including the fenced restart to UNKNOWN. This detects impossible
jumps despite consecutive revision numbers; it cannot reconstruct whether
past policy checks or effects were genuine. Under the serialized supervisor
lock, an exact queued ticket can be removed only after a trusted sealed
snapshot of that task supersedes its revision and previous workers are fenced.
Recovery never starts a service. The native smoke exercises both recovery and
queue retirement without a side effect. The trusted fencing and durable store
remain external preconditions.

On fenced restart, `ready_queue.reconcile` requires the exact ticket and a sealed durable record. Exact READY keeps its queue position; a strictly newer revision retires the ticket; older, corrupt or contradictory snapshots stop reconciliation. The resulting candidate still needs serialized durable publication and separate dispatch authorization.
