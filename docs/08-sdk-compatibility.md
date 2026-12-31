# 08 — SDK, installation, and HemoCompat

## SDK and native applications

A versioned manifest contains app ID, version, ABI, dependencies, hashes/signature, commands, requested capabilities, classification, and limits. Package Manager staging → validation → transactional activation → confirmation; preserve the previous version until integrity is verified. Rebuildable catalog of manifests and objects. An app without permission cannot write to the system volume (for example, `vol://System` or its localized alias `vol://Sistema`). The .happ format is a candidate, not yet defined. In the hosted MVP, use a tool/service manifest; in the native profile, use ELF64 with an ABI note and validated segments.

File, task, event, window, IPC, clock, and networking APIs are defined by contracts; typed errors. The SDK does not pass arbitrary pointers between processes. Libraries and interfaces must allow applications to work without using AI.

## Layered compatibility

1. HemoShell translates known commands (not binaries).
2. Port source code to the Blood OS SDK/contracts.
3. Restricted x86-64 Linux ELF personality, initially simple static binaries. Translate syscalls, errno, signals, mmap, TLS, threads, futex, and path semantics only according to the support matrix. Dynamic linker/glibc are separate milestones.
4. Restricted PE32+/Win32 personality with loader APIs, imports, relocations, TLS callbacks, SEH, PEB/TEB, and selected functions. DirectX, COM, Windows drivers, and anti-cheat are outside the MVP.
5. Emulation/virtualization in a separate space: VM-exits, EPT/NPT, devices, and license requirements. Do not promise universal compatibility.

Each foreign process operates in a sandbox and does not inherit agent rights. Translating filesystems/names/registry does not grant access to volumes. Compatibility matrix by app and version with behavioral and regression tests and explicit failures.

Do not start with Windows/Linux compatibility; validate the native experience first. The hosted profile uses documented host OS mechanisms and does not claim that an application runs on the HematoOS kernel.
