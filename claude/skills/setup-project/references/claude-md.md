# CLAUDE.md sections

Fill every `<<placeholder>>` from step 1, or delete the line when the project has no
real answer. `brief` reads these sections by heading, so keep the headings exactly as
written.

Don't repeat what the project's CLAUDE.md or the files it points to already say: replace
the value with a pointer to where it is written, and drop a "Workflow" line an existing
rule already covers. Drop, too, the "Workflow" lines and phrases about what the project
doesn't have, such as E2E, a rendered UI, or external APIs.

```markdown
## Project facts

- Test: `<<test command>>`
- Typecheck: `<<typecheck command>>`
- Lint: `<<lint command>>`
- E2E: `<<e2e command>>` — <<which flows it covers>>
- Enforced by: <<git hook or CI workflow, and which of the checks above it runs>>
- Tests live in <<location and naming pattern>>; new tests follow the neighbouring files.
- Risk areas: <<path>> — <<why a subtle bug there is costly>>
- Conventions: <<where they are written, e.g. this file's sections, `.claude/rules/`, lint config>>
- External APIs to look up rather than recall: <<libraries>> (versions pinned in <<manifest>>)
- Running the app: `<<dev command>>` serves <<URL>>; <<seed data or login steps, if any>>

## Workflow

- Commit only when the checks above pass, including E2E when the change touches a flow
  it covers; never weaken a check or a test to get there.
- Before any non-trivial commit, run the `reviewer` agent without asking and resolve its
  blocking findings. Pass it the task, the risk areas, the convention files, and any
  done-conditions.
- Check rendered UI changes with `/run`, and pass `reviewer` the screenshots (saved
  outside the repository), the visual criteria, and "Product character".
- Propose `/brief` for long or multi-step tasks.
- Look up the external APIs above with the `researcher` agent, passing it the task, the
  libraries, and the manifest that pins them.
```

As its own section, leaving out a line that a file copied into `.claude/rules/` already
covers; drop the section when no line is left:

```markdown
## Conventions

- Commits: <<message format and granularity>>
- Language: <<language of code comments, commit messages, and docs>>
- <<any other convention the code or history follows>>
```

Only for a project with a rendered UI, as its own section:

```markdown
## Product character

<<three to five lines: what the app is, who uses it, the UI direction its styles already
show, and what it deliberately avoids>>
```
