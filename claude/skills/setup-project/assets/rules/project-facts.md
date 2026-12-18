# Project facts

- Test: `<<test command>>`
- Typecheck: `<<typecheck command>>`
- Lint: `<<lint command>>`
- E2E: `<<e2e command>>` — <<which flows it covers>>
- Enforced by: <<git hook or CI workflow, and which of the checks above it runs>>
- Tests live in <<location and naming pattern>>; new tests follow the neighbouring files.
- Risk areas: <<path>> — <<why a subtle bug there is costly>>
- Conventions: <<where they are written, e.g. `.claude/rules/`, CLAUDE.md, contributing guide, lint config>>
- External APIs to look up rather than recall: <<libraries>> (versions pinned in <<manifest>>)
- Running the app: `<<dev command>>` serves <<URL>>; <<seed data or login steps, if any>>
