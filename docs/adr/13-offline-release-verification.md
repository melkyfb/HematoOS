# ADR-13 — Proposed offline diagnostic release verification

Status: proposed for maintainer review; diagnostic profile only.

Use a separately trusted Ed25519 public key and detached signature over the
existing exact SHA256SUMS bytes. The checksum list binds the EFI executable,
QCOW2 image, README and provenance manifest; verify the signature first, then
the fixed names/digests and explicitly expected source commit. No key embedded
in an untrusted download is trusted. Keep the signing key offline and outside
CI, and use the host OpenSSL implementation rather than custom cryptography.
Run verification on a private, non-changing local directory. This verifier
does not activate, install, authenticate boot during firmware execution or
guarantee rollback prevention. A key lifecycle, rotation/revocation and trusted
monotonic release policy require separate decisions. CI generates ephemeral test
keys only and tests malicious manifests; it never signs a published release.
