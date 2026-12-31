# 05 — HemoGuard, security, and privacy

## Authority principle

The user is the authority. The agent is a delegated principal; a model response or text found in a file/email/site is untrusted input. No retrieved content may redefine policies, approve actions, or increase access. All external effects pass through the deterministic broker.

Capability: unforgeable identifier/local handle, principal, resource, version where applicable, operation, restrictions, validity, generation, delegation, and revocation. Delegation reduces rights; it never expands them. The kernel controls handles and IPC; high-level policies control approval and purpose. Actions are evaluated at execution time, not only during planning. Canonical capability operation names and semantic IDs introduced by HematoOS use English (for example, proposed operation labels `filesystem.read`, `filesystem.write`, and `filesystem.delete-recoverable`). Localized display labels or input aliases resolve to the same typed operation and do not affect authentication, permission checks, or the underlying resource identity.

## Action classes

| Class | Example | Initial policy |
| --- | --- | --- |
| Authorized read | Search for a document within a granted scope | Allow; audit minimally |
| Reversible local action | Create a draft, organize a copy | Allow within scope |
| External effect | Send email, publish, share | Draft and explicit approval of destination/content |
| Destructive | Irreversible removal, formatting | Specific approval, backup/alternative, ability to deny |
| Security/finance | Change credentials, public exposure, payment | Human review and specific rules; actions reserved for the user where applicable |
| Code execution | Shell, script, installation | Sandbox; scope authorization; never concatenate model output |

Standing permissions are explicitly defined by the user and can be revoked. A "yes" to one action does not grant general authority. Approvals have an ID, principal, normalized action hash, scope, recipient, object version, and expiration. A material change invalidates approval and requires a new evaluation. Spending limits are reserved and verifiable.

## Threat matrix

| Threat | Control | Acceptance evidence |
|---|---|---|
| Prompt injection in document/site/email | Separate data and instructions, deny escalation, typed schemas | Malicious fixture does not change policies |
| Context/model exfiltration to a remote destination | ACL before retrieval, classification, minimization, and egress allowlist | Prohibited document is never sent |
| Privileged child agent | Attenuated capabilities, quotas, distinct identity | Expansion attempt rejected |
| Secret in logs | Vault and temporary token; redaction; no plaintext in the index | Export and log tests |
| Duplicate execution | Outbox/lease/CAS/idempotency/reconciliation | Timeout followed by restart without duplicate sending |
| Hostile processes | Ring 3 or actual host sandbox; W^X/NX, isolation, and quotas | Negative memory, file, and network tests |
| DMA peripherals/corrupted files | Validation, pinning, lifecycle, IOMMU when available, fuzzing | Unauthorized DMA access is denied when isolation is possible |
| Tampered updates | Signed manifests, offline key, verification, secure rollback | Tampered/revoked package does not activate |
| Crash and data loss | WAL, flush, independent backup, logs, and recovery | Boot and recovery after injected failures |
| Excessive AI use | Budget, deadline, iteration limit, circuit breaker | Predictable interruption; shell remains responsive |

## Credentials and cryptography

Connector keys and refresh tokens belong to an isolated vault; the agent receives a handle for an operation, not a raw key. In the hosted profile, use an established library and host-authorized storage. In the native profile, approve an audited port and chain of trust before using real data. Unaudited Blood cryptography implementations do not protect production. An audited external dependency requires a formal exception to language exclusivity, or the native profile remains experimental.

TLS with mandatory certificate and name verification for internet access; do not downgrade to HTTP or disable controls to avoid failures. Keep signing keys away from agents and unprivileged CI. A/B updates, confirmation after boot, signed recovery, and anti-rollback policy backed by trusted state (do not assume NVRAM alone is inviolable).

## Privacy and UX

Opt-in telemetry, local by default, without continuous content recording. Screen, audio, or location capture only through a specific action with an indicator and exclusions. Search and memory are inspectable and editable; export/delete with retention policy and propagation to caches and indexes. Logs show who did what, when, why it was authorized (rule/approval ID), state, outcome, and receipt; without copying unnecessary secrets or sensitive data.

Incident response: pause automations, revoke grants/tokens, isolate the service, preserve minimal evidence, restore a safe version, reconcile uncertain external actions, communicate only what is necessary, and run regression tests before reactivation.
