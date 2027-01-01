# Single-producer SMP batch ownership

The boot CPU initializes the complete bounded queue and task records before
publishing the batch. Publication is dense and unique: no overwrites, holes,
or duplicated generation-scoped handles. Workers claim distinct indices
with the existing atomic increment. Destroy clears payload and result before
publishing FREE while retaining the generation against stale-handle reuse.

The native dispatch fixture exercises rejection of holes, repeats and
overwrites before releasing workers, then checks retired records after
completion on one, four and eight virtual CPUs. The single producer and
exclusive worker ownership are preconditions. This is not a concurrent
multi-producer scheduler, arbitrary task execution or production SMP isolation.
