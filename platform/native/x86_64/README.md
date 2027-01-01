# HematoOS x86-64 experiment

This research prototype runs in QEMU with legacy BIOS. The primary
product experience remains agent-first, with [Milo](https://github.com/melkyfb/milo)
as the replaceable default agent. The console is a diagnostic and
compatibility prototype for HemoShell. This workspace contains no agent
runtime. The FAT32 implementation is temporary and HemoFS remains planned.

## Source and responsibility

The [published checkpoint](https://github.com/melkyfb/blood/tree/11a5e7f9861c87940a3d27aee123ca42ef18bb1e)
preserves the previous compiler branch. The [working checkpoint](https://github.com/melkyfb/blood/tree/d1db74660729bdb01d2fae42fca045efb015d87f)
also includes the pending shell, keyboard and console changes. Import
commit b839634ea6c8c56425f17074c7f6ed22510ce6ef preserves 93 files with
their original Git blob IDs and modes under this directory. To inspect
earlier history, strip the platform/native/x86_64 prefix and use
`git log --follow d1db74660 -- PATH` in the Blood fork with the checkpoint
branch fetched. The [MIT license](LICENSE), [third-party notices](THIRD-PARTY-NOTICES.md)
and [Unicode license](UNICODE-LICENSE.txt) accompany the import. These
notices apply to their respective material.

| Owner | Contents |
| --- | --- |
| Blood fork | freestanding-x64 target, typed entry and LLVM code generation, SysV checks, static ELF linking, generic intrinsics and minimal QEMU smoke tests |
| Native boot and runtime | tools/freestanding/bios.S, start.S, kernel.ld, interrupt and user transition assembly, profile linker and user ABI |
| Kernel and drivers | freestanding/x86, memory, dispatch, preempt, smp, process and related fixtures |
| Storage and diagnostics | ATA, FAT32, VFS, VGA and PS/2, freestanding/shell, test programs and private disk builders |
| Native verification | boot-test, hardware-test and the process, storage, keyboard and shell suites |

## Reproduce on x86-64 Linux

Start from the HematoOS repository root. Use Blood 0.0.28 as the
bootstrap compiler. Local reference versions are Clang and LLVM 21.1.8,
GNU binutils 2.46 and QEMU 10.2.1. Install Bash, Git, Python 3, coreutils,
SeaBIOS and the standard VGA ROM. Put matching clang, llvm-link, llvm-dis,
opt and llc on PATH. CI separately exercises LLVM 23 on Ubuntu 24.04.
Use an empty writable temporary directory and only synthetic data.

```sh
export BLOOD_SOURCE="$(mktemp -d)/blood"
pin=$(cat platform/native/x86_64/blood.rev)
git clone --no-checkout https://github.com/melkyfb/blood.git "$BLOOD_SOURCE"
git -C "$BLOOD_SOURCE" switch --detach "$pin"
platform/native/x86_64/verify
```

The verifier checks the clean checkout and [pin](blood.rev), builds the
fork locally and prints its SHA-256. It runs the loader and exception
suite followed by Core, MMIO, CPU, memory, SMP, process, storage and
keyboard tests. Guest halts use timeouts plus exact debug bytes. Tests
create their own raw files. Never substitute a physical device.

## Run the diagnostic console

Continue in the same environment. Use a fresh output directory on each
build. Keep both images to preserve test edits across restarts.

```sh
out=$(mktemp -d)
export BLOOD_FS_COMPILER="$out/blood-fs"
(cd "$BLOOD_SOURCE" && blood build --dev blood.drive.main -o "$BLOOD_FS_COMPILER")
cd platform/native/x86_64
export PATH="$PWD/tools/freestanding:$PATH" BLOOD_STD_STORE=0
(cd freestanding/shell && "$BLOOD_FS_COMPILER" build --offline --target freestanding-x64 -o "$out/shell.elf")
for app in hello answer; do
  (cd "freestanding/$app" && BLOOD_FS_USER=1 "$BLOOD_FS_COMPILER" build --offline --target freestanding-x64 -o "$out/$app.elf")
done
disk "$out/shell.elf" "$out/shell.img"
volume "$out/data.img" --program "$out/hello.elf" --elf "answer=$out/answer.elf"
qemu-system-x86_64 -accel tcg -m 64M -boot c -nic none \
  -drive file="$out/shell.img",format=raw,if=ide,index=0 \
  -drive file="$out/data.img",format=raw,if=ide,index=1
```

Try `ls`, `exec answer`, `mkdir docs`, `cd docs`, `put todo test` and
`cat todo`. See the [technical reference](freestanding/README.md) and
[decision record](../../../docs/adr/06-native-prototype.md). This evidence
covers only part of G0. UEFI, real hardware, production security and
general filesystem compatibility remain unverified.
