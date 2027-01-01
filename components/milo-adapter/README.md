# Hosted Milo M0 contract transport

Milo currently offers a synthetic validation CLI, not a running AgentProvider.
This isolated Checkpoint H0 fixture binds the exact real CLI request/response
contract demonstrated by [Milo's native README](https://github.com/melkyfb/milo/blob/d060311b337c6ca5cf378eae70dae9d70d1bc234/native/README.md).
It distinguishes a valid synthetic request, a denied foreign scope and a
malformed request. A Blood verifier checks the response structure, ordering,
scope and sanitized error codes. A successful result is validation only, not
permission for an action or a completed knowledge search.

Run `./verify` for Blood tests and the expected response; the real CLI is
explicitly skipped. To exercise the actual transport on Linux/Pop!_OS, build the
trusted pinned Milo checkout as instructed in Milo's native README (including
its local Rust contract helper), then run `MILO_SOURCE=/path/to/milo ./verify`.
The runner accepts only the fixed synthetic JSON, limits time and reply size,
and verifies the pinned source commit and clean tracked files. The maintainer
must independently trust the built binary and helper. No user files, credentials,
model calls or external effects are used.

The runtime agent lifecycle, task persistence, approval broker and actual Milo
AgentProvider adapter remain separate implementation steps.

## Supervisor integration fixture

The synthetic reply verifier is now exercised against an independent
HemoGuard planning snapshot. A valid response can produce only an
approval-pending successor; stale, wrong-provider, wrong-task, malformed
and duplicate proposals fail closed. A private Linux file harness uses a
lock, fsync and atomic replacement to persist the fixed successor, then
starts a new Blood process to verify replay rejection. The harness is not
a production store, real worker fence, model gateway or action executor.
No real Milo run, service, connector, approval or effect occurs.

## Transactional dispatch fixture

The Blood dispatcher requires a sealed READY snapshot, exact approval identity
and revision, unexpired grant/approval/lease, matching worker and fence. The
host-only SQLite WAL fixture tests compare-and-set, rollback and a committed
RUNNING snapshot, then advances a synthetic trusted fence and records UNKNOWN
on restart. Old workers and replayed requests cannot dispatch. SQLite and the
Python transport are verification scaffolding, not a native dependency or
production broker. No real approval, connector, worker or effect occurs.

## Controlled local effect fixture

The validated synthetic Milo DTO can create only PENDING. A separate trusted approval binds the fixed action and content digest; the Blood supervisor transitions to READY and then RUNNING under the current lease and fencing generation. A hosted deterministic broker creates one fixed synthetic draft in a private temporary directory using exclusive, non-following file creation, fsyncs file and directory, independently verifies exact content, then requests VERIFYING and SUCCEEDED through Blood receipt policy. The matrix tests missing/stale approval, changed action, stale lease, missing/mismatched receipt, repeat dispatch, symlink denial, and restart before or after the real local effect. In-flight tasks become UNKNOWN after fencing and never automatically repeat.

Python/SQLite implements the disposable host test persistence and file boundary; policy is Blood. No model output becomes a command or pathname. The real pinned Milo CLI remains opt-in, and no actual personal data, external service, general tool execution or distributed-worker fencing is claimed.

## Native service route parity

The same scalar `hemoguard.routes` policy checks an explicit principal, provider, service, resource, version, required right, grant generation and expiry. Only metadata read and the fixed synthetic draft write are routable; writes also require separately verified action approval. The hosted fixture re-evaluates the route under its writer lock immediately before the fixed local effect. Altered selectors, stale/revoked grants and insufficient rights cannot cause the effect. The native portable-components smoke uses the same policy to read or modify a fixed, disposable RAM word; negative modes must preserve it. This is not an actual Milo provider, native filesystem service, kernel-issued unforgeable handle, or real personal-data access.
