# CI-gated opt-in squash merge

The normal GitHub auto-merge switch is disabled and the main ruleset is not
enforced. This optional Actions gate is separate from the native setting.
The owner must review and merge this workflow first. It never checks out a
PR head in a write-enabled job. It uses the trusted main revision, reads
the applicable literal PR path filters, verifies all corresponding runs
and reported checks on the exact PR head, and requests a SHA-guarded squash
merge only when GitHub reports a clean merge and no changes-requested reviews.

Scope: the original PRs #87–92 with their exact branches, and future explicit
same-repository `codex/automerge/` branches authored by melkyfb. Drafts,
forks, changes to workflows or engineering policy, no-CI changes, unfamiliar
path filters, failed, pending or missing checks are never auto-merged.
Inspect the gate run logs for the blocking workflow and link. The gate runs
after existing CI completions and checks hourly for missed events. It
processes at most one PR per run so the next run uses current policy.
No automatic retry of deterministic test failures or AI-generated repair is
performed by Actions. It is not a substitute for an enforced branch ruleset,
strict up-to-date-base CI, code review, or security auditing.
