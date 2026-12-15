---
name: setup-project
description: Sets up (or audits) a project's Claude Code working setup so long tasks can run autonomously — "Project facts" and "Workflow" sections in CLAUDE.md, the reviewer and researcher subagents, and the brief skill, plus project-specific files the user accepts, all kept in the repository.
disable-model-invocation: true
---

# Set up a project

This skill writes the project's own working setup — its commands, risk areas, workflow,
and agents — and keeps it in the repository. The written files stand on their own rather
than relying on the user's global CLAUDE.md, and take precedence where the two differ.

The setup rests on three things:

- **Facts live in one place**: the "Project facts" section of CLAUDE.md, which the main
  conversation always loads. `brief` reads it there. The agents start without CLAUDE.md
  (`omitClaudeMd`) and get what they need in the delegation prompt, as "Workflow"
  directs, so their definitions stand on their own. The agent and skill templates are
  copied verbatim, so updating them is an overwrite, never a merge.
- **Checks belong to the repository**: the main conversation runs them before every
  commit, and a git hook or CI enforces them for everyone. This skill records the
  commands; it doesn't build that enforcement.
- **Judgment comes from an independent reviewer**: a subagent that didn't write the change
  reviews it for correctness, security, and tests before each non-trivial commit.

## What gets written

| Target | Source | When |
| --- | --- | --- |
| `CLAUDE.md` sections "Project facts", "Workflow" (and "Product character") | `references/claude-md.md`, filled in | always ("Product character" only for a rendered UI) |
| `.claude/agents/reviewer.md` | `references/agents/reviewer.md`, verbatim | always |
| `.claude/agents/researcher.md` | `references/agents/researcher.md`, verbatim | always |
| `.claude/skills/brief/SKILL.md` | `references/skills/brief.md`, verbatim | always |

Beyond these, the skill proposes project-specific skills, agents, or `.claude/rules/`
files and writes the ones the user accepts. They belong to the project once written, so
a later run leaves them alone.

Implementation stays in the main conversation; agents only investigate or review.
Codebase search is the built-in `Explore` agent, and a rendered UI is captured with the
built-in `/run` skill in the main conversation and judged by `reviewer` from screenshots,
so neither gets a project agent of its own. Review is a project agent rather than the
built-in `/code-review`, because the gate needs the task, done-conditions, visual
criteria, and screenshots passed in and a blocking/non-blocking verdict; the built-in
review runs at PR time through `/ship`.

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
- External libraries whose API is fast-moving or easy to misremember.
- The existing CLAUDE.md, `.claude/agents/`, `.claude/skills/`, and `.claude/rules/`,
  read in full.
- Candidates for project-specific files, each backed by evidence in the repository or its
  git history and not covered by an existing file: a multi-step procedure that recurs
  (a skill), a check that the same kind of mistake keeps calling for and that a
  risk-area line can't convey (an agent), a convention that holds only under certain
  paths (a rule). Finding none is a normal result.

## 2. Confirm

Show the drafted CLAUDE.md sections in full and list every file to create, overwrite, or
leave alone. Files this skill owns (the paths in the table above, and CLAUDE.md
sections with the same headings) are overwritten. Anything else — other agents or skills,
other CLAUDE.md sections, an existing "Product character" section — is left untouched; if
something there conflicts with the new setup, raise it here.

List the project-specific candidates separately, each with its evidence, its path, and
what it would contain, and let the user accept or decline each one.

If no git hook or CI runs the checks, or none scans for secrets, recommend adding them;
that is separate work outside this skill.

Write nothing before the user signs off. In audit mode, stop after this step: report what
would change and write nothing.

## 3. Write

- Merge the filled-in sections into CLAUDE.md, replacing earlier versions of the same
  sections. "Product character" is written only when missing; once it exists it belongs
  to the user.
- Copy the templates verbatim.
- Write the accepted project-specific files, under names the templates don't use. State
  when to use a skill or agent in its own `description`, not in "Workflow", which the
  next run overwrites.

## 4. Check

- Every command in "Project facts" exists; run the cheap ones (typecheck, lint) once to
  confirm they work.
- No `<<placeholder>>` is left in CLAUDE.md.
- Frontmatter in the copied and newly written files is intact, and every agent
  "Workflow" names, other than built-in ones such as `Explore`, exists in
  `.claude/agents/`.
