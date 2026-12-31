# 06 — HemoShell, HemoConnect, and HemoDesktop

## HemoShell

Two clearly distinct modes: conversational (intent, plan, tools) and literal command (lexer/parser, AST, argv, redirection, and pipeline). Do not turn arbitrary text into shell commands by concatenation. Do not automatically promote intent to terminal code. An unknown command produces help or a question, not approximate execution.

### Canonical English command set

**Language decision:** English is the canonical language of the native HemoShell grammar, not just its documentation. Command names, subcommands, long option names, help text, command IDs, and technical diagnostics default to English. A user's conversational language, file/directory names, volume display names, and optional localized alias packs remain independent of this decision. The commands below are specification proposals, not implemented or frozen ABI.

| Intent | Canonical native command | Windows/Linux compatibility syntax (validated subsets) | Optional Portuguese alias |
|---|---|---|---|
| list | `list` | `ls`, `dir` | `listar` |
| enter directory | `enter` | `cd` | `entrar` |
| show location | `where` | `pwd` | `onde` |
| read | `read` | `cat`, `type` | `ler` |
| copy | `copy` | `cp`, `copy` | `copiar` |
| move | `move` | `mv`, `move` | `mover` |
| recoverable delete | `delete` | `rm`, `del` (validated subset only) | `apagar` |
| list processes/tasks | `tasks` | `ps`, `tasklist` | `tarefas` |
| clear terminal | `clear` | `clear`, `cls` | `limpar` |
| inspect command usage | `help` | — | — |
| inspect named volumes | `volume list` | — | — |
| initialize a volume | `volume format` | — | — |
| check volume integrity | `volume check` | — | — |
| recover volume data | `volume recover` | — | — |
| export volume data | `volume export` | — | — |
| manage a volume snapshot | `volume snapshot` | — | — |

The proposed `volume` namespace disambiguates filesystem administration from ordinary file commands. Destructive administration remains blocked until the contract, authorization, explicit volume identity, backup, and confirmation rules are implemented and reviewed.

Localized aliases are opt-in and terminate at the canonical parser: `listar` resolves to `list`, never the other way around. A translated command resolves to the same typed operation and receives the same authorization checks as its canonical name. Neither alias packs nor compatibility translation may add capabilities, reinterpret unknown options, or change destructive behavior. The English grammar is always available; no Portuguese alias is required for standard operation.

### Proposed grammar and examples

Native syntax uses English verbs and subcommands. The initial grammar is intentionally narrow:

```text
command       = verb [subcommand] { option | argument }
verb          = "list" | "enter" | "where" | "read" | "copy" | "move"
              | "delete" | "tasks" | "clear" | "help" | "volume"
subcommand    = "list" | "format" | "check" | "recover" | "export" | "snapshot"
                # only when verb is "volume"
long-option   = "--" english-option-name
```

Each command has its own typed argument/option schema with exact arity and permitted operations. Candidate long options use English kebab-case: `--recursive`, `--overwrite`, `--force`, and `--dry-run`. These are names reserved for future explicit contracts, not a promise that these options are available. Reject unknown flags; `--force` must never bypass a capability, approval, or safety requirement. Short flags and Windows-style switches are compatibility syntax only and require validated mappings. Paths are opaque arguments, not text to be translated.

Examples of proposed canonical English usage (not commands to run against the current repository):

```text
list vol://System/Apps
enter vol://Personal/Documents
where
read "report draft.txt"
copy "report draft.txt" vol://Work/Projects/
move "proposal.txt" vol://Work/Projects/
help delete
tasks
clear
volume list
volume check vol://Personal/
```

The canonical example aliases are `System`, `Personal`, and `Work`; display aliases such as `Sistema`, `Pessoal`, and `Trabalho` may be configured per principal and resolve to the same authorized UUIDs. No alias grants access. User-defined names and Unicode filenames are preserved exactly under the filesystem normalization policy.

The semantic translator parses known flags and arguments, maps paths safely to volumes, and shows behavioral differences when needed. Options such as recursion/overwrite/force, wildcards, symlinks, and escapes require an explicit contract. Command translation is not binary compatibility. Typed redirection, pipes, stdout/stderr; output quotas; exit code; capability-based current directory. Opt-in administration; history without secrets and with deletion.

### Acceptance requirements for English-first shell behavior

| Scenario | Expected behavior after implementation |
|---|---|
| Default locale and help | `help` lists canonical English verbs/subcommands and applicable option names, with English diagnostics by default |
| Literal command | `list vol://System/Apps` yields a typed list action with the resolved, authorized volume identity |
| Compatibility command | `ls` and `dir` map to the same list operation only for supported arguments/options |
| Optional language pack | With Portuguese aliases disabled, `listar` in literal mode produces unknown-command help; with the explicit alias enabled, it maps to canonical `list` |
| Conversational Portuguese | A natural-language request may produce a typed English command intent, but is not concatenated into executable shell text |
| Unknown option | An unsupported flag returns a typed error; no approximate execution |
| Localized path | A user-defined volume alias or Unicode filename remains unchanged as data; resolution stays capability-scoped |
| Destructive alias/flag | Translation of `rm`, `del`, or `apagar`, or a future `--force`, cannot bypass policy, approval, or a required backup |
| Unambiguous logging | Record the canonical English operation ID and resolved object identity, without leaking private arguments or credentials |

These are proposed acceptance tests for H0/H3 and native parity when the shell is implemented. No current parser or runtime implementation is claimed.

## HemoConnect

Versioned tool registry. Each tool declares input/output schema, read/write operations, scopes, environment, transmitted data, effect classification, dry-run, idempotency, timeout, and verification method.

Local and external connectors use isolated credentials; formal interfaces with HTTP/JSON and tool protocols (for example, MCP, only when implementation and permission enforcement have been validated). An external connector does not grant authority by itself. Restrict destinations, egress, files, and calls; import authorized metadata first; execute actions with a temporary token.

## HemoDesktop

Hybrid interface: global chat, activity panel, verifiable results, documents, permissions, calendar, search, and terminal. The UI does not present progress as success before evidence exists. It shows active context, sources and versions, connection/model status, cost, and actions awaiting approval.

Document flow: thumbnail/preview, exact version, comparison, source, and actions; also "open in file explorer" for inspection. Optional classic file explorer. Disk-space panel: explain disk usage by category, recommend organization, offer reversible recovery; never silently delete Downloads.

Accessibility: keyboard, visible focus, text, contrast, scaling, screen readers, configurable shortcuts. Physical input and capture are explicitly controlled; apps do not read buffers from other windows without authorization.

The hosted profile uses a supported graphics backend on the host. The native profile starts with GOP/framebuffer, then a compositor and VirtIO-gpu. Shared surfaces with size, stride, format, limits, damage, fence, and quota; the compositor enforces clipping, z-order, and focus. 3D rendering and real GPU support come only after the 2D foundation has been approved.
