# Generation-bound mailbox grants

The private buffered IPC calls 8 and 9 require a supervisor-owned grant, not just a guessed PID. Two 32-byte records at `0x23040` store the exact owner PID, peer PID and direction bits (1 = send, 2 = receive); the last word is reserved. New processes default to no grant, and the bootstrap may grant rights only once while both processes are READY. No user syscall creates grants. Reaping or cancelling clears them; slot reuse starts with a new owner generation and no rights.

Both calls require a nonzero, exact peer selector. Missing rights, wrong caller generation and zero selectors return -13; a different peer returns -3. Send also checks the live peer generation and state. Receive checks the recorded sender PID before copying, even if the original sender has already exited. Queue occupancy, record length and user buffer validation remain enforced. Denials leave the queue unmodified. Successful receive clears the full slot before publishing the new head.

The existing native fixture checks default deny on reuse, wrong direction, zero selectors, stale peer identities, invalid grants, duplicate grants, normal queue traffic and both SMP directions. Legacy unscoped calls 2 and 3 now return ENOSYS and are permanently reserved within this private experimental ABI. All message exchanges go through the grant-checked buffered calls, including the bidirectional SMP fixture. This remains a private two-slot SPSC profile with a bootstrap-owned lifecycle; it is not a general capability transport, concurrent retirement protocol, or production security boundary.

## Supervisor-only revocation and generation handoff

Two private 32-byte escrow records at 0x23080 and 0x230a0 hold source PID, exact next generation PID, peer PID and attenuated rights. Only the bootstrap, while processes are READY, may revoke or schedule a handoff. Scheduling immediately removes all rights from the source; it cannot receive a replacement grant while a ticket exists. Retirement and exact successor creation are required before one-time acceptance with the same live peer generation. A cancelled successor or explicit revocation clears the ticket; a stale peer cannot be retargeted. There is no live user-to-user grant transfer or concurrent revocation. The actual ring-three fixture checks denied operations after revocation, allowed send after handoff, denied receive on reduced rights and delivery to the peer. The bootstrap tests replay, stale peer and cancellation. The kernel-owned snapshot is not a public capability ABI.

## Bounded wait variants

Private syscall 20 (send) and 21 (receive) use the same exact peer,
generation, scoped grant, checked buffer and four-message SPSC queue as 8/9.
They retry a full or empty queue for at most 8192 pause iterations, rechecking
authority on each attempt. Completion preserves FIFO order and the existing
zeroization protocol; timeout preserves queue state and returns EAGAIN.
This is bounded polling, not scheduler-integrated sleep/wake or indefinite
blocking. Existing 8/9 are still nonblocking and unchanged.
