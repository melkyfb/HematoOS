# Bounded supervisor virtual runs

The BIOS boot CPU can acquire one to eight contiguous virtual pages inside
the existing supervisor-only NX mapping window. Physical frames may be
noncontiguous. First-fit search skips occupied entries and excludes the
final guard page. Frames are acquired and zeroed individually; publish the
base only after success, and retire the acquired prefix on exhaustion.

Retirement preflights every PTE using the existing pinned-frame and
duplicate-alias validation before scrubbing and releasing. The trusted
caller owns the exact range; there is no allocation ID table, userspace
mapping ABI, SMP TLB shootdown or concurrent allocation. A corruption during
rollback requires operator recovery, not retry.

The system fixture covers adjacent runs, invalid page counts, a forged hole,
double release, guard exclusion, neighbor preservation, and complete zeroing
on reuse. Existing heap initialization and negative checks run afterward.
