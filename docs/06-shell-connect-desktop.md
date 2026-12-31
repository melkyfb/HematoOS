# 06 — HemoShell, HemoConnect, and HemoDesktop

## HemoShell

Two clearly distinct modes: conversational (intent, plan, tools) and literal command (lexer/parser, AST, argv, redirection, and pipeline). Do not turn arbitrary text into shell commands by concatenation. Do not automatically promote intent to terminal code. An unknown command produces help or a question, not approximate execution.

English is the default for proposed native command names. Localized aliases, including the original Portuguese examples, may be recognized explicitly; foreign commands are translated only within validated subsets.

| Intent | Native (English default) | Recognized translation / candidate localized alias |
|---|---|---|
| list | list | ls, dir, listar |
| enter | enter | cd, entrar |
| show location | where | pwd, onde |
| read | read | cat, type, ler |
| copy | copy | cp, copiar |
| move | move | mv, mover |
| recoverable delete | delete | rm, del (validated subset only), apagar |
| processes | tasks | ps, tasklist, tarefas |
| clear terminal | clear | cls, limpar |

The semantic translator parses known flags and arguments, maps paths safely to volumes, and shows behavioral differences when needed. Options such as recursion/overwrite/force, wildcards, symlinks, and escapes require an explicit contract. Command translation is not binary compatibility. Typed redirection, pipes, stdout/stderr; output quotas; exit code; capability-based current directory. Opt-in administration; history without secrets and with deletion.

## HemoConnect

Versioned tool registry. Each tool declares input/output schema, read/write operations, scopes, environment, transmitted data, effect classification, dry-run, idempotency, timeout, and verification method.

Local and external connectors use isolated credentials; formal interfaces with HTTP/JSON and tool protocols (for example, MCP, only when implementation and permission enforcement have been validated). An external connector does not grant authority by itself. Restrict destinations, egress, files, and calls; import authorized metadata first; execute actions with a temporary token.

## HemoDesktop

Hybrid interface: global chat, activity panel, verifiable results, documents, permissions, calendar, search, and terminal. The UI does not present progress as success before evidence exists. It shows active context, sources and versions, connection/model status, cost, and actions awaiting approval.

Document flow: thumbnail/preview, exact version, comparison, source, and actions; also "open in file explorer" for inspection. Optional classic file explorer. Disk-space panel: explain disk usage by category, recommend organization, offer reversible recovery; never silently delete Downloads.

Accessibility: keyboard, visible focus, text, contrast, scaling, screen readers, configurable shortcuts. Physical input and capture are explicitly controlled; apps do not read buffers from other windows without authorization.

The hosted profile uses a supported graphics backend on the host. The native profile starts with GOP/framebuffer, then a compositor and VirtIO-gpu. Shared surfaces with size, stride, format, limits, damage, fence, and quota; the compositor enforces clipping, z-order, and focus. 3D rendering and real GPU support come only after the 2D foundation has been approved.
