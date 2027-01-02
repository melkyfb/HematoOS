# HematoOS

![HematoOS — The computer manages resources. People manage their goals.](docs/assets/readme-banner.svg)

[![Native x86-64 CI](https://github.com/melkyfb/HematoOS/actions/workflows/native-x64.yml/badge.svg?branch=main)](https://github.com/melkyfb/HematoOS/actions/workflows/native-x64.yml)
[![Portable components CI](https://github.com/melkyfb/HematoOS/actions/workflows/portable-components.yml/badge.svg?branch=main)](https://github.com/melkyfb/HematoOS/actions/workflows/portable-components.yml)
[![UEFI GOP CI](https://github.com/melkyfb/HematoOS/actions/workflows/uefi-gop.yml/badge.svg?branch=main)](https://github.com/melkyfb/HematoOS/actions/workflows/uefi-gop.yml)

[Prototype](platform/native/x86_64/README.md) · [Native CI and artifacts](https://github.com/melkyfb/HematoOS/actions)

**An operating system native to artificial intelligence agents.**

The computer manages resources. People manage their goals.

HematoOS proposes an experience in which users describe what they want to accomplish instead of having to master file locations, application organization, or the details of individual tools. The system interprets intents, gathers authorized context, presents results, and executes controlled actions.

**Research status.** The [native x86-64 experiment](platform/native/x86_64/README.md) boots trusted Blood programs in QEMU. It provides early ELF and kernel evidence for the v0.2 specification. The agent runtime, HemoFS and an installable system remain planned.

## What makes HematoOS different

- **Agent-native:** persistent agents, tasks, intents, policies, and events are first-class objects alongside traditional processes.
- **Conversational:** asking "open the final version of yesterday's document" is as natural as opening a folder. The visual interface remains available for inspection and control.
- **Milo by default:** the personal agent [Milo](https://github.com/melkyfb/milo) will be the first primary agent, replaceable through an open contract.
- **Contextual and local-first:** memory identifies objects, projects, versions, and relationships without requiring users to memorize paths. All retrieved information respects the original access restrictions.
- **Controlled autonomy:** the agent plans; a deterministic executor checks permissions, scope, consequences, and approvals before acting.
- **Independent:** the long-term goal is a native kernel and services written in Blood; the initial agent-native prototype may run on Linux without being presented as an independent OS.
- **Open interfaces:** SDK, tool contracts, and explicit formats; foreign compatibility comes after the native experience.

## Proposed components

| Component | Responsibility |
| --- | --- |
| HemoKernel | CPU, memory, isolation, scheduler, IPC, drivers, and resources |
| HemoFS | Named volumes, files, B-Tree, and WAL journaling |
| HemoShell | Terminal, natural language, semantic translation of Windows/Linux commands |
| HemoAgent | Supervisor, replaceable agent contract, Milo by default, specialists, and durable tasks |
| HemoMemory | Context, history, semantic index, provenance, and search |
| HemoGuard | Capabilities, policies, approval, auditing, and execution control |
| HemoFlow | Events, scheduling, queues, workflows, and retries |
| HemoConnect | Adapters for external tools and services |
| HemoCompat | Selective source and binary compatibility with foreign systems |
| HemoDesktop | Native visual interface, chat, activity, compositor, and accessibility |

## Read the specification

1. [Vision, requirements, and experience](docs/01-vision.md)
2. [Overall architecture and boundaries](docs/02-architecture.md)
3. [Agents, intents, and durable execution](docs/03-agents.md)
4. [Memory, context, and HemoFS](docs/04-memory-filesystem.md)
5. [HemoGuard: security and privacy](docs/05-security.md)
6. [HemoShell, tools, and interfaces](docs/06-shell-connect-desktop.md)
7. [Kernel, boot, toolchain, and hardware](docs/07-kernel-platform.md)
8. [HemoCompat, SDK, and installation](docs/08-sdk-compatibility.md)
9. [Roadmap, tests, and acceptance criteria](docs/09-roadmap-verification.md)
10. [Repository strategy and contributions](docs/10-repository-governance.md)
11. [Architecture decision records (ADRs)](docs/adr/README.md)
12. [Normative and technical references](docs/11-references.md)

## Initial strategy: monorepo

The monorepo contains the architecture specification and an isolated native experiment. The [Blood toolchain](https://github.com/melkyfb/blood) has a separate release cycle. The [compiler pin](platform/native/x86_64/blood.rev) identifies the exact revision used for the native tests.

There are currently no build or installation commands: the documented gates must be approved before implementation begins.

## Contribution language

English is the default language for this repository, its development workflow, and the proposed canonical HemoShell syntax (verbs, subcommands, option names, technical diagnostics, and default volume examples). See [CONTRIBUTING.md](CONTRIBUTING.md) and [AGENTS.md](AGENTS.md). The future product must still support user-selected languages, localized content, and international input.

**License for original code:** pending the maintainer's decision; the fact that the repository is public does not automatically grant a redistribution license. The upstream Blood MIT license does not determine HematoOS's license.
