# 10 — Repository strategy and governance

## Decision: modular monorepo for HematoOS

Initially the interfaces evolve together. A monorepo enables atomic contract changes, shared fixtures, traceable ADRs, unified CI, and lower agent coordination costs. It does not mean compiling everything into a single binary or allowing circular dependencies.

```text
HematoOS/
  README.md
  docs/                       # specification and ADRs (existing)
  contracts/                  # versioned schemas (future)
  kernel/                     # arch/x64, mm, sched, ipc (future)
  boot/                       # UEFI loader, BootInfo (future)
  hal/                        # CPU, IRQ, clock, MMIO (future)
  drivers/                    # pci, block, gpu, input, net, audio (future)
  fs/hemofs/                  # B-Tree, WAL, recovery tools (future)
  services/
    agent/ memory/ guard/ flow/ connect/ catalog/ display/ input/
  shell/ desktop/ sdk/ compat/
  platform/hosted/ platform/native/
  tests/ fixtures/ tools/ ci/ # no personal data (future)
```

The tree above is **planned**. The BIOS prototype is isolated under platform/native/x86_64.

## Repositories that must remain independent

- [Milo](https://github.com/melkyfb/milo): default agent and independent local-first project. Do not import a copy of its code: reference releases/commits and contracts, and contribute upstream to Milo itself.
- [Blood toolchain fork](https://github.com/melkyfb/blood): separate history, issues, releases, and upstream cycle; HematoOS pins the approved version.
- Third-party integrations/projects: versioned dependencies, not mandatory forks inside the monorepo. Plugins may adopt separate lifecycles once the API stabilizes.

Only split a module into another repository when it has a stable interface, genuinely independent maintenance/release cycle, a need for permission isolation, or proven CI cost. Until then, multiple repositories create unnecessary coordination.

## Engineering policy

Unidirectional dependencies: contracts/core do not depend on UI; hardware boundaries are in HAL; HemoGuard does not depend on the model; connectors and UI depend on the broker; the kernel does not depend on semantic memory. Test each workspace in isolation. Use small commits with RF/ADR traceability, ABI/format changelogs, and PRs with tests and review. The main branch documents actual state; experiments have gates and rollback.

Prohibit credentials, private data, logs containing PII, and test keys that could be confused with production keys. Review licenses and SBOMs before distributing code; the license for original code remains pending. A public project declaration does not automatically grant a license.

## Default development language

English is the canonical language for project-owned engineering artifacts, including specifications, ADRs, source comments, new identifiers, diagnostics, contributions, and agent-generated work. Preserve stable identifiers and existing contracts, and retain explicitly localized examples or fixtures. The language of user conversations, user data, and the future localized product is not restricted by this policy. See [CONTRIBUTING.md](../CONTRIBUTING.md) and [AGENTS.md](../AGENTS.md).
