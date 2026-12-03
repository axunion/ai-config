---
name: refresh-instructions
description: "Audit this project's Claude instruction files (CLAUDE.md, AGENTS.md, rules, agents, skills, commands, output styles) and its auto-memory against the current Claude 5 prompting and model-selection guidance, report findings, and offer to apply them."
disable-model-invocation: true
allowed-tools: Read, Glob, Grep, WebFetch
---

# Instruction refresh

Always produce the report first (section 5); its end says when to ask about applying fixes. Only touch a file if the user answers yes — otherwise this stays read-only: never edit, delete, or rewrite any file.

Check `references/prompting-guidance.md` first — it's the checklist this audit runs against, with the official-doc rationale for each category and the recommended action labels (`remove` / `condense` / `rewrite` / `stale` / `keep`). If a finding feels borderline, re-fetch the official URLs listed at the top of that file rather than guessing.

## 1. Collect the files in scope

Don't assume a layout: find every file Claude Code would load for this project. Search from the repository root down and from the start directory up to it, skipping dependency and build output (`node_modules`, `vendor`, `dist`, ...). Include git-ignored files, since `CLAUDE.local.md` is usually ignored but still loaded.

- `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`, and `AGENTS.md` at any depth, plus what they `@import`, recursively (paths resolve from the importing file).
- In every `.claude/` directory: `rules/` and `agents/` recursively, each skill's whole folder (every text file, not only `SKILL.md`), `commands/`, and `output-styles/`.
- Auto memory: the memory directory the session's system prompt names. If it names none, use `autoMemoryDirectory` from settings, or else `~/.claude/projects/<project>/memory/` keyed by the git repository root. If the directory doesn't exist, skip it and say so.

Follow symlinks and audit each target once. A file this project imports or links to is in scope wherever it lives, but if it lies outside the repository and isn't this project's memory, report its findings as judgment calls: fix it from the repository that holds it. Leave out installed plugins, managed policy files, and user-level files under `~/.claude` other than this project's memory: they apply beyond this project, so audit them from the repository that holds them. In the scope list, mark files Claude Code won't load under current settings, such as `AGENTS.md` next to a `CLAUDE.md`, or a path in `claudeMdExcludes`; that is itself a finding.

For each file, work out which models read it, following "Who reads each file" in the reference: note the main session's model and the `model:` / `effort:` frontmatter of every agent and skill file.

List what you found before analyzing it, with each file's readers, so the user can see the scope.

## 2. Walk each file against the checklist

For each file, look for the categories in `references/prompting-guidance.md`. Read the whole file section by section — don't stop scanning a file once you've matched one category; a single file can have several independent findings in different parts of it, and satisfying one category elsewhere in the file doesn't mean the rest is clean. For every hit, capture:

- **File and location** (quote the offending sentence/section, don't paraphrase it away)
- **Category** (one from the reference file)
- **Applies to** (the reader models the finding holds for)
- **Why** (one line — tie it back to the specific official-guidance point, not a vague "this seems old")
- **Suggested action** (`remove` / `condense` / `rewrite` / `stale`, or none for a judgment call)

Don't flag project-specific decisions (commit format, naming conventions, domain rules, stack choices) just because they overlap in spirit with something the model now does by default — only flag near-verbatim restatements of generic model-behavior guidance, per the exception notes in the reference file. When genuinely unsure whether something is project-specific intent vs. leftover model workaround, say so in the finding instead of silently dropping it or over-flagging it.

## 3. Cross-file checks

Run category 6 of the reference across all files in scope together, not one file at a time; grep to confirm a reference is broken rather than judging from the filename.

## 4. Memory hygiene

Category 7 in the reference file lists what to flag here. Three things it doesn't say, which is where most of the judgment lives:

- Staleness is about correctness, not age. A months-old memory that's still true isn't a finding.
- Read every memory file `MEMORY.md` indexes end to end; section 2's don't-stop-at-the-first-hit rule applies here too.
- Cross-check concrete factual claims (file paths, scope statements, "X is unconnected/pending") against the current state of the files they describe. That's where staleness is cheapest to confirm rather than guess at.

## 5. Report

Output a Markdown report directly in the conversation (do not write it to a file unless the user asks). Group by source file. Under each file, list findings in the format above. Skip files with nothing to report — don't pad the output with "no issues found" boilerplate for every clean file; a one-line summary count is enough (e.g. "3 files reviewed, no findings").

If there are zero findings, or none of them carries an action, stop here — don't ask anything.

If there is at least one finding, call `AskUserQuestion` with one question: header "Apply fixes?", asking whether to apply the fixes above to the working tree now, with exactly two options — "Apply the fixes" (recommended) and "No, report only". Don't offer a partial-apply or per-category option; keep the choice binary.

## 6. Apply fixes (only if the user chooses to)

- Apply only what's in the report from this same run — no new findings, no scope creep beyond the reference file's categories.
- `remove`: delete the offending sentence/section. `condense`: shorten in place, keeping the intent. `rewrite`: replace with the corrected wording. `stale`: fix or remove the stale reference per its specific finding. Leave anything you marked as a judgment call ("not sure if project-specific") unmodified and call it out instead.
- Memory files sit outside the repository, so `git diff` can't restore them. Before the first edit or deletion there, copy the memory directory to a sibling `memory.bak-<YYYYMMDD-HHMMSS>` directory and name that path in the final summary. In the same step, delete sibling `memory.bak-*` directories whose name timestamp is more than 30 days old, and list the ones deleted; by then any regression from that run's edits would have surfaced.
- Make surgical edits — touch only the flagged lines, don't reformat or restructure surrounding content.
- If two findings in the same file conflict or overlap, resolve by hand rather than applying both mechanically.
- After editing, list which findings were applied, which were skipped and why (e.g. ambiguous, conflicting, needs human judgment), and remind the user to review the diff (`git diff`) before committing — this skill does not commit on its own. Name edited memory files by path, since `git diff` doesn't show them. Add that edited instruction files take effect in new sessions, not the current one.
