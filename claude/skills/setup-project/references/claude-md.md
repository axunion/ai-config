# CLAUDE.md sections

Fill every `<<placeholder>>` from step 1, or delete the line when the project has no
real answer. `brief` reads these sections by heading, so keep the headings exactly as
written.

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

- Every behavior change starts with a test that fails without it; then implement until
  it passes. Before each commit, run the test, typecheck, and lint commands above in
  full, not just the tests near the change, plus E2E when the change touches a flow it
  covers, and commit only when all pass. Fix the cause; never weaken a check or a test's
  intent.
- Before committing anything beyond a trivial change, run the `reviewer` agent without
  asking. It starts without this file, so give it the task, the risk areas and
  convention files named above, and, when `/brief` set them, the current milestone's
  done-conditions. Trivial means a typo, a config tweak, or a few lines outside the risk
  areas that change no public interface or rendered screen; when in doubt, it isn't.
  Resolve every blocking finding and re-run reviewer until none remain; answer a finding
  you judge wrong with the reason instead of a change. Weigh non-blocking findings
  yourself.
- When the change touches rendered UI, check it with `/run` while implementing; before
  review, save screenshots of the screens, states, and viewports its visual criteria
  name (agreed in `/brief`, or with the user otherwise), outside the repository, and
  give reviewer the criteria, the paths, and "Product character".
- Long or multi-step tasks: propose `/brief`, which agrees the goal and done-conditions
  and produces a `/goal` condition that runs this loop for each milestone.
- Implementation always stays in this conversation. Use the built-in `Explore` agent for
  codebase search and `researcher` for the external APIs listed above, giving it the
  task, the libraries, and the manifest that pins them.
```

Only for a project with a rendered UI, as its own section:

```markdown
## Product character

<<three to five lines: what the app is, who uses it, the UI direction its styles already
show, and what it deliberately avoids>>
```
