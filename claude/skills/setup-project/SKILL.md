---
name: setup-project
description: Sets up (or audits) a project's Claude Code working setup so Claude works from the same rules for everyone and long tasks can run autonomously — project facts, workflow, and convention rule files, the reviewer and researcher subagents, and the brief skill, plus project-specific files the user accepts, all kept in the repository.
disable-model-invocation: true
---

# Set up a project

This skill writes the project's own working setup — its commands, risk areas, workflow,
conventions, and agents — and keeps it in the repository, so Claude works from the same
rules whoever runs it and long tasks can run autonomously. The written files stand on
their own rather than relying on the user's global CLAUDE.md, which collaborators,
other machines, and cloud sessions may not have.

The setup lives in files under `.claude/`; CLAUDE.md stays the project's own. The setup
rests on five things:

- **Facts live in one place**: `.claude/rules/project-facts.md`, which the main
  conversation always loads. `brief` reads it there. The agents don't rely on the
  project's instruction files: `omitClaudeMd` drops CLAUDE.md, and the docs leave open
  whether rules still load. They get what they need in the delegation prompt, as the
  workflow rule directs, so their definitions stand on their own. `researcher` and
  `brief` work the same way in every project, so they are copied verbatim. What counts as a mistake does
  differ, so `reviewer` also carries a "Project-specific checks" section, which applies
  even when the delegation prompt leaves something out.
- **What the project already says wins**: the files add only what is missing and point
  to the rest, so no rule is written twice and left to drift. This covers only what the
  project wrote itself, not what an earlier run of this skill left behind.
- **Every run starts over**: the files in the table below are derived again
  from the repository as it is now. Earlier output is a source of candidates, never a
  reason to keep something, so instructions don't pile up from run to run.
- **Checks belong to the repository**: the main conversation runs them before every
  commit, and a git hook or CI enforces them for everyone. This skill records the
  commands; it doesn't build that enforcement.
- **Judgment comes from an independent reviewer**: a subagent that didn't write the change
  reviews it for correctness, security, and tests before each non-trivial commit.

## What gets written

| Target | Source | When |
| --- | --- | --- |
| `.claude/rules/project-facts.md` | `references/templates/project-facts.md`, filled in | always |
| `.claude/rules/workflow.md` | `references/templates/workflow.md`, trimmed | always |
| `.claude/rules/conventions.md` | `references/templates/conventions.md`, filled in | when a convention is left after the copied rules |
| `.claude/rules/product-character.md` | `references/templates/product-character.md`, filled in | for a rendered UI |
| `.claude/agents/reviewer.md` | `references/agents/reviewer.md`, with "Project-specific checks" filled in | always |
| `.claude/agents/researcher.md` | `references/agents/researcher.md`, verbatim | always |
| `.claude/skills/brief/SKILL.md` | `references/skills/brief.md`, verbatim | always |
| `.claude/rules/<name>.md` | `references/rules/<name>.md`, verbatim | each file the user accepts |

"Always" gives way when the user keeps an existing agent or skill with the same role
(step 2).

Beyond these, the skill proposes project-specific skills, agents, or `.claude/rules/`
files and writes the ones the user accepts. They belong to the project once written.

Implementation stays in the main conversation; agents only investigate or review.
Codebase search is the built-in `Explore` agent, and a rendered UI is captured with the
built-in `/run` skill in the main conversation and judged by `reviewer` from screenshots,
so neither gets a project agent of its own. Review is a project agent rather than the
built-in `/code-review`, because the gate needs the task, done-conditions, visual
criteria, and screenshots passed in and a blocking/non-blocking verdict; the built-in
review runs at PR time through `/ship`.

Fill every `<<placeholder>>` from step 1, or delete the line when the project has no real
answer. Don't repeat what CLAUDE.md or the files it points to already say: replace the
value with a pointer to where it is written. Leave out a conventions line a copied rule
already covers, a workflow line an existing rule already covers, and the workflow lines
and phrases about what the project doesn't have, such as E2E, a rendered UI, or external
APIs. Keep the file names exactly as written: `brief` and the workflow rule refer to them.

## 1. Learn the project

Read, don't assume:

- The manifest (`package.json`, `pyproject.toml`, `Cargo.toml`, `go.mod`, ...) for the
  real test, typecheck, lint, e2e, and dev-server commands.
- What already enforces the checks: a git hook manager (husky, lefthook, pre-commit, ...)
  and CI workflows (`.github/workflows/`, ...), which checks they run, and whether a
  secret scanner is among them.
- Where tests live and how they are named, and whether an e2e suite exists.
- Whether the project renders a UI, and if so how to launch it for `/run` (URL, port,
  seed data or login steps) and its character: what it is, who uses it, the direction its
  styles already show.
- Risk areas: directories where a subtle bug is costly (domain logic, billing, auth, a
  protocol boundary, anything handling untrusted input). If nothing clearly fits, ask the
  user rather than guess.
- Where conventions are written (CLAUDE.md, `.claude/rules/`, contributing guide, lint
  config).
- The conventions that shape the code and history but aren't written down yet: commit
  message format and granularity, the language of code comments and docs, and the like.
  Take them from what the git history and existing files consistently show. Where those
  show nothing on a topic a file in `references/rules/` covers, offer that file whole
  instead. The user's global CLAUDE.md holds only personal rules; never carry them into
  the project.
- External libraries whose API is fast-moving or easy to misremember.
- The existing CLAUDE.md, `.claude/agents/`, `.claude/skills/`, and `.claude/rules/`,
  read in full.
- Checks for `reviewer`'s "Project-specific checks": concrete mistakes this project is
  prone to, each backed by the code or by past fixes in the git history. Leave out what
  the project facts, a written convention, or the template's general checks already cover.
  Finding none is a normal result.
- Candidates for project-specific files, each backed by evidence in the repository or its
  git history and not covered by an existing file: a multi-step procedure that recurs
  (a skill), an investigation or review that needs its own context or tools and doesn't
  fit as a line in `reviewer`'s checks (an agent), a convention that holds only under certain
  paths (a rule). Finding none is a normal result.

## 2. Confirm

Show the drafted filled-in files in full and list every file to create, replace, delete,
or leave alone. Files this skill owns (the paths in the table above) are replaced whole.
Anything else — CLAUDE.md, other agents, skills, or rules — is left untouched unless the
user agrees to a change.
Where an existing rule conflicts with the new setup, show both and let the user choose; by
default the existing rule stands and the new file is adjusted to it. CLAUDE.md sections
headed "Project facts", "Workflow", "Conventions", or "Product character" duplicate the
new files: propose removing them, and carry what they hold that the repository can't
show into the new files.

If an existing agent or skill already fills the role of `reviewer`, `researcher`, or
`brief`, including one at the same path that didn't come from these templates, show both
and let the user choose which to use. Likewise for a rule file at the same path as one in
`references/rules/` whose content differs from it.

When files this skill owns already exist, list every project-specific item the new
draft drops or changes — a check, a convention, a fact, a line of the product character
— with the reason. The user names the ones to keep, such as a decision the
repository can't show; the rest go. Separately, propose deleting agents, skills, and
rules whose evidence is gone or that look left over from an earlier setup.

Let the user accept or decline each of these individually:

- Project-specific checks for `reviewer`, with their evidence.
- Conventions taken from the repository.
- Files from `references/rules/`. Declining one the project already has a copy of
  deletes that copy.
- Project-specific files, with their evidence, path, and contents.

If no git hook or CI runs the checks, or none scans for secrets, recommend adding them;
that is separate work outside this skill.

Write nothing before the user signs off. In audit mode, stop after this step: report what
would change and write nothing.

## 3. Write

- Write the filled-in files, replacing earlier versions whole rather than merging into
  them, and remove the CLAUDE.md sections whose removal the user accepted.
- Copy `researcher` and `brief` verbatim. Copy `reviewer` with the accepted checks filled
  in, or without the "Project-specific checks" section when there are none.
- Delete only the files whose deletion the user accepted.
- Where the user kept an existing agent or skill, skip that template and name the existing
  one in the workflow rule instead.
- Copy the accepted files from `references/rules/` verbatim, under the same names, so a
  later run replaces them whole and the diff shows exactly what changed.
- Write the accepted project-specific files, under names the templates and
  `references/rules/` don't use. State when to use a skill or agent in its own
  `description`, not in the workflow rule, which the next run overwrites.

## 4. Check

- Every command in the project facts exists; run the cheap ones (typecheck, lint) once to
  confirm they work.
- No `<<placeholder>>` is left in the written files, and they neither repeat nor
  contradict CLAUDE.md or each other.
- Frontmatter in the copied and newly written files is intact, and every agent and skill
  the workflow rule names exists in `.claude/` or is built in.
