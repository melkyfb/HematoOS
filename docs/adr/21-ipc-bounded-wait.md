# ADR 21 — Bounded mailbox wait variants

Reintegrate #54 (revocation and attenuated generation handoff). Add opt-in
private syscalls 20 and 21, preserving 8 and 9 for immediate nonblocking
send/receive. The wait implementation uses an explicitly capped number of
PAUSE iterations while repeating the real mailbox operation and authority
checks. Exhaustion returns EAGAIN. There is no unbounded spin or peer-controlled
timeout, and invalid buffer, grant or endpoint errors return immediately.
The Ring 3 tests fill/drain the real queue, exercise timeouts and denial,
and exchange messages on the existing SMP fixture.

This is an intermediate bounded wait, not sleeping process state or a
scheduler wakeup protocol. Scheduler integration requires context ownership,
wake/cancel races, timeout semantics and a separate design review.
