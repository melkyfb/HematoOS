# HematoOS agent instructions

## Default language

English is the canonical development language. Write project-owned documentation, README files, architecture decisions (ADRs), plans, source comments, docstrings, new code identifiers, technical diagnostics, logs, test names, commit messages, issue/PR titles and descriptions, and release notes in clear English. Apply the same rule to generated artifacts and tool output intentionally checked into the repository.

Keep existing public identifiers, protocol fields, contract IDs, paths, command aliases, product names (HematoOS, HemoShell, HemoFS, and the other Hemo components), and third-party material intact unless an explicitly reviewed migration is required. Never translate executable literals or data merely to make them English. Preserve localized UI resource values, user input, multilingual examples, Unicode/input fixtures, and their expected outputs. English is the engineering default, not a restriction on user language. In HemoShell, always define canonical command verbs, subcommands, long options, help, diagnostics, operation IDs, and default volume examples in English; localized command/volume aliases may be opt-in and must never redefine permissions. Refer to the [HemoShell specification](docs/06-shell-connect-desktop.md). Reply to the user in their chosen language unless they ask otherwise.

Review new or edited project-owned prose for English and accurate technical meaning before every commit. Language review is contextual; non-ASCII characters alone are not a reason to fail a contribution. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Engineering boundaries

- Read the relevant specification and ADRs in [docs/](docs/) first.
- Keep HemoAgent proposals separate from deterministic execution and approval. Do not let agents escalate privileges.
- Work in small, isolated branches. Preserve contracts, existing behavior, and evidence; document changes with an ADR when required.
- Follow [the engineering and verification gates](docs/09-roadmap-verification.md). Do not claim implementation, passing tests, or compatibility without evidence.
- Never include secrets or personal data; do not deploy or incur costs without authorization.
