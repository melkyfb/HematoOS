# ADR 29 — Trusted-main opt-in CI merge policy

Status: proposed; repository owner review required.

## Context

The GitHub native auto-merge setting is disabled and the main ruleset is not enforced. The prototype has path-filtered CI workflows, so waiting for every workflow on every PR would never complete. No PR should merge automatically merely because one job passes.

## Decision

Use a trusted-main Actions gate that enumerates applicable workflows and requires each expected workflow plus every reported check/status to succeed on the exact head. Restrict automatic squash merge to the explicitly opted-in in-repository branches in the policy, verify the author and target, and pass the tested SHA to the merge API. Refuse draft, fork, policy and workflow changes, stale or ambiguous evidence, or changes-requested reviews. Only the main job has write permission and it never evaluates PR code or artifacts. Processing is serialized; one merge per gate run. Read-only policy tests run on pull requests.

## Limitations

This optional gate does not activate native GitHub auto-merge, provide enforced branch protection or make the tested merge base strictly up to date. The GitHub token must be permitted to merge. A failed CI is reported in Actions logs and remains blocked; the gate acquires no AI credentials and cannot repair source. The owner must review and manually merge the policy before it can act. Disable the workflow to stop it. Details and opt-in scope: [CI gate](../../.github/CI-AUTOMERGE.md).
