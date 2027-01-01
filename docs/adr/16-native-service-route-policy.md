# ADR-16 — Granular service routes shared by hosted and native fixtures

Status: proposed for maintainer review, 2027-01-01. Owners: HematoOS maintainers. Gates H3 and G5.

The prior hosted local executor relied on a broad scope check and a sealed task approval. Rather than accept a generic execute permission or duplicate hosted/native logic, restrict this fixture to two typed operation/service pairs, metadata read and fixed draft create. A shared allocation-free Blood predicate compares broker-authoritative principal/provider, service, resource/version, rights, generation and expiry. A separate approval binds protected writes. Request selectors are not capabilities; model output cannot supply grant state.

The hosted single-worker fixture checks the same route when dispatching and again immediately before creating its exclusive fixed draft, while holding SQLite's existing writer lock. The native smoke uses the same predicate before accessing one known, E820-validated RAM word, with no disk, external calls or model. Test denial for foreign principal/provider, unknown service/operation, mismatched scope/version, inadequate rights, stale generation, expired grant and missing write approval. Host tests and native QEMU markers are required; local Python/Bash syntax checks are not complete verification.

This private policy is not a stable wire format, token authentication, actual Milo service, native secure handle broker, distributed fencing or a production security boundary. Review before adding services or changing canonical contracts. Revert this fixture and its tests together if the experimental gate fails.
