# ADR-33: Volatile native HemoGuard proposal boundary

Status: Proposed, bounded integrated diagnostic fixture.
Date: 2027-01-02.
Owners: HematoOS native, HemoGuard and Milo-adapter maintainers.

The hosted Milo contract and the portable HemoGuard supervisor have
independent evidence but no integrated native execution path. Choose a
single fixed synthetic provider proposal and a single fixed local draft
action in the boot shell. Reuse the canonical portable HemoGuard package in
the staged shell build; do not admit the hosted JSON runtime to freestanding.

The idle boot CPU alone owns the private 0x2a800..0x2a830 scratch interval,
reserved apart from the HemoFS buffers and outside dynamic allocator RAM.
It stores only a sealed volatile supervisor snapshot, one registry ticket,
a ready queue, a bound approval revision and a private word. A provider
cannot grant rights; an explicit console command is the only fixture
approval. A fixed scoped grant, exact revision, current queue/service ticket
and synthetic logical lease are evaluated independently before RUNNING,
queue consumption, the private word write and receipt verification.
Approvals and state are cleared on a cold boot. This is not durable
supervision, actual permission authentication, real time/lease fencing,
a transport to a Milo process, a model call, or any external effect.

Tests use actual QEMU shell commands to deny foreign, unapproved, revoked
and repeated proposals, confirm the single bounded effect and cold-boot
approval loss, and verify the data disk hash on revocation. A purpose-built
isolated Ring 3 fixture attempts to read the private record, must receive
page-fault vector 14, and must not disrupt a healthy subsequent process.
Raw and QCOW2 paths share this code. Any failure blocks merge. Reverse by
removing the broker command and package staging; no user ABI, filesystem
format or boot policy changes are needed. Durable generic task storage,
real identity/approval/lease fencing and Milo transport require separate
reviewed milestones.
