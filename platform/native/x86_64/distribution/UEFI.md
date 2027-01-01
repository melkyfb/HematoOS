# HematoOS experimental UEFI diagnostic

This is a standalone GPT/ESP QCOW2 boot diagnostic, not a kernel installer,
desktop ISO or supported update. The image includes the inspected Blood PE32+
EFI application at EFI/BOOT/BOOTX64.EFI. The workflow validates the EFI binary,
FAT32 readback, QCOW2 integrity and a second actual OVMF boot. The expected
debug console marker is UEBS after ExitBootServices, then the guest halts.

## Run on Pop!_OS in a private QEMU VM

Install QEMU and OVMF using the distribution package manager. Extract the
artifact in a private directory and verify its checksums. Use a fresh copy of
the matching OVMF variables file and never substitute host disks.

```sh
sha256sum -c SHA256SUMS
cp /usr/share/OVMF/OVMF_VARS_4M.fd ./vars.fd
qemu-system-x86_64 -machine q35 -accel tcg -m 128M -nodefaults \
  -display none -no-reboot -nic none -boot order=c \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd \
  -drive if=pflash,format=raw,file=./vars.fd \
  -drive if=virtio,format=qcow2,readonly=on,file=hematoos-uefi-diagnostic.qcow2 \
  -debugcon stdio
```

Expect UEBS; stop the intentionally halted VM with Ctrl+C. If your distribution
uses different OVMF names, select a matching code/variables pair. The diagnostic
does not provide a shell (use the separate BIOS diagnostic for that).
The supplied SHA256 list is an integrity check, not a signature or secure
update chain. Secure Boot, a production kernel loader, installers and signed
releases are not claimed. CI only uploads development artifacts.

## Build

Use the existing pinned Blood/LLVM 23 toolchain, QEMU, OVMF, qemu-utils, gdisk
and mtools. Set BLOOD_SOURCE to the clean pinned fork checkout and run
`platform/native/x86_64/distribution/build-uefi-diagnostic ./uefi-artifacts`
from the repository root. The destination must not exist.

## Proposed detached signature verification

After a maintainer has reviewed a diagnostic artifact, an offline signing
process can sign the exact checksum bytes using an independently managed
Ed25519 key. Never place the key in the repository or CI.

```sh
openssl pkeyutl -sign -inkey /offline/private-ed25519.pem -rawin \
  -in SHA256SUMS -out SHA256SUMS.sig
```

A recipient with an independently trusted public key and expected full commit
can run `verify-release ARTIFACT_DIRECTORY TRUSTED_PUBLIC_KEY EXPECTED_COMMIT`.
No genuine release key or signed release has been created by this fixture.
A successful verification does not install or launch the artifact.
