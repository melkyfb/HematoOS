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
