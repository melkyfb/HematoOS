# HematoOS x86-64 integration alpha candidate (BIOS)

Experimental integrated kernel, Blood shell, user programs and a small
HemoFS text WAL extent in a disposable VM. This is not a release, installer,
UEFI system, full filesystem or production security boundary.

## Run on Pop!_OS/Linux

Download and unpack the CI artifact into a private directory:
`hematoos-x86_64-bios-diagnostic` (the artifact's build manifest identifies\nthe integration alpha candidate).

```sh
sudo apt install qemu-system-x86 qemu-system-gui qemu-utils python3
sha256sum -c SHA256SUMS
bash run-vm
```

Keep both packaged QCOW2 files together: the first is the boot disk and the
second is the FAT32/HemoFS data disk. Default launch disconnects networking, uses one emulated CPU and discards
writes with QEMU snapshot mode. This is a native guest, not a Linux process.
To preserve experimental changes, choose a NEW private directory:

```sh
bash run-vm --persist-dir ./my-hemato-test
# Close the VM, then boot the same private disk copies again:
bash run-vm --resume-dir ./my-hemato-test
```

Never attach physical devices, sensitive files or shared directories.
The manifest detects corruption relative to the supplied manifest, not
authenticity. The launcher checks standalone regular QCOW2 files and never
overwrites a preexisting destination.

Try this smoke sequence in the guest:

```text
help
ls
run answer
run fault
run answer
cd /hemo
put note integrated
cat note
halt
```

Expected: normal exit 17, isolated page fault 14, normal exit 17 again,
and the text integrated. After reopening a persistent private directory,
`cd /hemo` then `cat note` should return that same text. The HemoFS
trial supports only one short text file and eight committed versions; torn
tail recovery is read-only. FAT32 remains the temporary application volume.

From the idle text shell, type `desktop` to enter the two-window graphical
checkpoint. Move the virtual PS/2 mouse, click to focus a window and drag
its title bar to move it. F or Tab cycles focus and z-order, M minimizes the
focused window, R restores both, and Q halts the guest. Restart the VM to
return to HemoShell. This is an exclusive one-way VGA demo with no client
applications or USB/absolute pointer support.

Before entering the desktop, try the local synthetic HemoGuard flow:
`guard status`, `guard propose`, `guard run` (denied), `guard approve`,
`guard run`, `guard value`, then `guard run` again (denied). The only approved
effect is a fixed private RAM word. The proposal is a stand-in for the Milo
boundary, not a running model or real agent. Cold boot resets all volatile
approvals. No host file, connector, network call or durable effect is used.

## Build locally

Install Blood 0.0.28 bootstrap, LLVM/Clang 23, GNU binutils, Python 3 and
QEMU; set BLOOD_SOURCE to a clean checkout at the pin in
platform/native/x86_64/blood.rev. From the repository root:

```sh
export PATH="/usr/lib/llvm-23/bin:$PATH"
export BLOOD_SOURCE=/path/to/blood
platform/native/x86_64/distribution/build-diagnostic ./integration-artifacts
```

The builder converts the raw boot/data files to standalone QCOW2 and checks
byte equivalence. It boots independent QCOW2 copies through the shell,
process fault, HemoFS, cold-reboot, graphical scanout and local HemoGuard
tests before packaging the pristine
images, checksum manifest, provenance and launcher. The pristine image
checksums must remain unchanged across guest testing. The separate native CI
covers raw images, torn-tail recovery and corruption refusal.

