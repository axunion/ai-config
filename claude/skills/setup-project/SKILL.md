---
name: setup-project
description: Sets up (or audits) a project's Claude Code working setup so long tasks can run autonomously — "Project facts" and "Workflow" sections in CLAUDE.md, the reviewer (and optionally researcher) subagents, and the brief skill, all kept in the repository. Explicit invocation only — use when the user asks to "set up Claude for this project", "audit our Claude setup", or "update the project's Claude setup".
disable-model-invocation: true
---

# Set up a project

The user's global CLAUDE.md holds how they work everywhere (approach, testing style,
commits, secrets). This skill writes only what names something in this project — its
commands, risk areas, and agents — and keeps it in the repository.

The setup rests on three things:

- **Facts live in one place**: the "Project facts" section of CLAUDE.md, which the main
  conversation and every subagent load. The agents and `brief` read every
  project-specific fact from there, so they are copied verbatim and updating them is an
  overwrite, never a merge.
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
| `.claude/agents/researcher.md` | `references/agents/researcher.md`, verbatim | the project leans on external APIs that are easy to get wrong from memory |
| `.claude/skills/brief/SKILL.md` | `references/skills/brief.md`, verbatim | always |
| `.claude/skills/kickoff/` | — | deleted if present; `brief` replaces it |
| `.claude/agents/tester.md` | — | deleted if present; the main conversation runs the checks itself |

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
- External libraries whose API is fast-moving or easy to misremember — this alone decides
  whether `researcher` is installed.
- The existing CLAUDE.md, `.claude/agents/`, and `.claude/skills/`, read in full.
- The model provider (`env` in the settings files). Outside the Anthropic API the
  `opus`/`sonnet` aliases the agents pin can resolve to older models; raise it in step 2.

## 2. Confirm

Show the drafted CLAUDE.md sections in full and list every file to create, overwrite,
delete, or leave alone. Files this skill owns (the paths in the table above, and CLAUDE.md
sections with the same headings) are overwritten. Anything else — other agents or skills,
other CLAUDE.md sections, an existing "Product character" section — is left untouched; if
something there conflicts with the new setup, raise it here.

If no git hook or CI runs the checks, or none scans for secrets, recommend adding them;
that is separate work outside this skill.

Write nothing before the user signs off. In audit mode, stop after this step: report what
would change and write nothing.

## 3. Write

- Merge the filled-in sections into CLAUDE.md, replacing earlier versions of the same
  sections. "Product character" is written only when missing; once it exists it belongs
  to the user.
- Copy the templates verbatim and delete the paths the table marks for deletion. When
  `researcher` is not installed, drop its mentions from the "Workflow" and "Project facts"
  sections.

## 4. Check

- Every command in "Project facts" exists; run the cheap ones (typecheck, lint) once to
  confirm they work.
- No `<<placeholder>>` is left in CLAUDE.md.
- Frontmatter in the copied files is intact, and every agent "Workflow" names exists in
  `.claude/agents/`.
