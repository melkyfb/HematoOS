# HematoOS x86-64 BIOS diagnostic image

This development artifact contains a bootable legacy BIOS Blood shell and a
separate disposable FAT32 data image with two demo ELF programs, one deliberate
fault fixture and a private experimental HemoFS text-log extent. It is not a
production OS, UEFI kernel image, ISO, installer, or stable HemoFS volume.

## Run in a VM

Unpack the CI artifact into a private directory. On Pop!_OS/Linux install
`qemu-system-x86` and `qemu-utils` using the distribution package manager.
Before launching, verify the downloaded files:

```sh
sha256sum -c SHA256SUMS
qemu-system-x86_64 -accel tcg -m 64M -boot c -nic none -snapshot \
  -drive file=hematoos-boot.qcow2,format=qcow2,if=ide,index=0 \
  -drive file=hematoos-data.qcow2,format=qcow2,if=ide,index=1
```

Try `help`, `ls`, `cat`, `run answer`, and `run program` in the console. `run fault` must report `fault 14`; run `run answer` again to confirm the guest is still responsive.
For the private text-log experiment, try `cd /hemo`, `put NOTE Hello`,
`ls` and `cat NOTE`. See the freestanding integration notes for limits.
Snapshot mode discards session changes. To experiment with persistence, copy
both QCOW2 files into a private working directory and remove `-snapshot`.
Never substitute a physical drive, mount real files, or attach sensitive data.
The prototype has no production-grade isolation, Secure Boot, or automatic
updates. SHA256 verifies integrity against the supplied manifest, not authenticity.

## Build locally

From the repository root, with the existing native build prerequisites
(Blood 0.0.28, LLVM/Clang 23, GNU binutils, Python 3 and QEMU), set
`BLOOD_SOURCE` to the clean fork checkout at `platform/native/x86_64/blood.rev`.
Run:

```sh
export PATH="/usr/lib/llvm-23/bin:$PATH"
export BLOOD_SOURCE=/path/to/blood
platform/native/x86_64/distribution/build-diagnostic ./diagnostic-artifacts
```

Choose a destination that does not exist; the script will not overwrite a disk
or directory. The build tests private raw copies through the existing keyboard
and cold-reboot regression tests. It converts the untouched raw images to
standalone QCOW2, checks structural integrity and byte equivalence, and produces
a provenance manifest and SHA256 checksums. This does not promise bit-for-bit
reproducibility of the compiler or release signing. The PR CI publishes only a
short-lived downloadable test artifact, not a release.
