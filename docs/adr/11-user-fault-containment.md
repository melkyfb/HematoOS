# ADR-11 — Contain selected synchronous process faults

Status: proposed for maintainer review on 2027-01-01. Related gates: G1 and
G2; related decisions: ADR-02 and ADR-06. Owner: HematoOS maintainers.

## Context and decision

The generic exception handler currently halts the machine for exceptions
other than the breakpoint/IRQ fixtures. The Ring 3 process ABI already
keeps a private kernel stack per worker and restores the caller's CR3,
MSRs, flags, registers and TSS RSP0 on exit. Reuse that exit path for the
selected synchronous faults #DE, #UD, #GP and #PF with the process ABI's
user CS (0x43). Check the correct saved CS offset for error-code and
non-error-code frames. The separate fixed INT 0x80 probe remains unchanged.
Never resume a faulting process instruction. Use internal termination
status 512 + vector, distinct from normal 0–255 exits and the existing
256 reap sentinel. This is an experimental diagnostic result, not a
stable user-facing syscall or SDK ABI.

## Alternatives and limits

Halting every guest is simpler but violates the isolation goal; returning
to the faulting instruction loops; implementing demand paging or POSIX
signals now would require a general fault model. Kernel faults, unexpected
exceptions, NMI, double fault and faults outside the process ABI still halt.
No change is proposed to scheduler migration, general copyin/copyout,
nested exceptions, SMP shootdown or hardware security guarantees. The
kernel only executes trusted fixture binaries in disposable QEMU guests.
The assembly is limited to the existing interrupt-frame and context
transition boundary; policy and regression checks remain Blood code.

## Acceptance and evidence

The native process fixture builds four synthetic ELF programs. On each
boot, a process fails via one selected exception and a healthy peer exits
normally. The failed slot is re-used, the status is checked, CR3 is restored
to the boot root, stale PIDs are rejected and all extent bits are returned.
The existing process, SMP and kernel-exception tests must remain green.
No production promotion or general fault-isolation claim without review,
passed QEMU evidence and broader fault coverage.

## Reversal

Revert the exception-dispatch and process-fixture changes together if any
existing boot or scheduler test regresses. No disk-format changes.

### Follow-up fixture

Retiring or cancelling a stopped process scrubs its entire bootstrap-owned extent
before returning its bit to the pool. The fixture also exercises supervisor-only
read, RX-page write and NX-stack execution attempts at known addresses; checks
CR2 for each page fault, verifies the stack PTE before the NX probe, and checks
that the retired extent is zero without modifying a distinct peer's extent.
The existing single bootstrap owner remains responsible for creation, cancellation
and reaping. This does not introduce a new concurrent ownership protocol.
