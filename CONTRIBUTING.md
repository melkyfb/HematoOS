# Contributing to HematoOS

HematoOS is a research-stage architecture specification. Read the [project overview](README.md), [architecture decisions](docs/adr/README.md), [repository governance](docs/10-repository-governance.md), and [verification gates](docs/09-roadmap-verification.md) before proposing changes.

## Language policy

English is the default for all project-owned development artifacts:

- Markdown documentation, README files, specifications, diagrams, ADRs, and implementation plans.
- Source comments/docstrings, new code identifiers and API names, developer diagnostics, logs, test names, and CI descriptions.
- Commit messages, branch names, issue/PR titles and descriptions, and release notes.
- Output from development agents intended for the repository.

Use clear technical English, preserving normative terms such as MUST/SHOULD/MAY where applicable. Use the same meaning and terminology across HematoOS, Milo, and their contracts. Do not translate existing stable API identifiers, paths, protocol keys, diagnostic codes, requirement IDs, or command aliases as part of unrelated work.

HemoShell's canonical grammar, command verbs and subcommands, option names, operation/capability identifiers, and default volume examples are English. Portuguese or other localized aliases are optional input/display translations, never the canonical grammar. See [HemoShell](docs/06-shell-connect-desktop.md).

English development standards do not prevent internationalization: user-entered text, localized interface resources, multilingual/Unicode fixtures, expected output for localization tests, references, proper names, and third-party licensed material may use their original language. User-selected language takes precedence in user-facing experiences. Preserve technical validity and attribution. Historical commits and external reports are not rewritten.

## Review checklist

- Project-owned prose and new identifiers are in English.
- Markdown links, code blocks, diagrams, protocol names, examples, requirement IDs, and commands still work or accurately represent proposed contracts.
- Localized data and test fixtures retain their intended meaning and exact content.
- Any required architecture or compatibility changes have a reviewed ADR; no hidden behavioral changes in a translation.
- Report checks and limitations honestly. Language is reviewed contextually rather than rejected solely on a language detector or non-ASCII heuristic.

Use small branches with reviewable commits and PRs. Do not remove tests to pass a gate. Use synthetic data; never commit credentials or personal data. The repository's public status is not a redistribution license; consult the maintainer before distribution.
