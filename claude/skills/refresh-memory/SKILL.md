---
name: refresh-memory
description: "Review the current project's auto memory as a whole — wrong or stale facts, duplicates, index drift, accumulated cautions, old-model workarounds — report findings, and offer to apply them. Other projects' memory and Claude Code's other data are out of scope."
disable-model-invocation: true
allowed-tools: Read, Glob, Grep
---

# Memory refresh

Claude keeps auto memory tidy as it goes: it updates rather than duplicates when it writes,
and checks a recalled memory against the repo before relying on it. Both act only on the
memory in hand. Nothing reviews the directory as a whole, so stale entries nobody recalls,
cautions that pile up over time, and an index growing past what loads at startup go
unnoticed. This skill is that whole-directory review, meant to run now and then.

The review is read-only until the user agrees to the fixes: the memory directory isn't under
version control, so an edit there can't be undone with git.

## Scope

- The memory directory the session's system prompt names, else
  `~/.claude/projects/<project>/memory/`. If it is missing or empty, say so and stop.
- Every file in it, not only those `MEMORY.md` indexes.
- The repository (files and git history), read only to verify memory claims and to spot
  memory that restates what it already records.

Session transcripts and other data under `~/.claude/projects/`, other projects' memory, and
user-level files stay unopened. Instruction files are audited with `/doctor prompt-audit`.

How memory loads, from https://code.claude.com/docs/en/memory: the first 200 lines or 25 KB
of `MEMORY.md` load at startup, and topic files load when Claude reads them. The format
each file should follow is the one the session's system prompt specifies.

## What to look for

Read every file whole; one file can hold several findings.

1. **Wrong facts.** Check each concrete claim (paths, commands, "X is pending", "Y isn't
   connected") against the repository. Staleness is about correctness, not age: an old
   memory that's still true is fine. → `stale`, with the corrected text or removal
2. **Duplicates.** Two memories covering the same fact, or a memory restating what
   `CLAUDE.md`, the code, or git history already records. → `merge` or `remove`
3. **Index drift.** `MEMORY.md` lines pointing at missing files; files it doesn't index
   (nothing leads Claude to them); lines carrying the fact itself instead of a one-line pointer;
   entries past the 200-line / 25 KB limit; files not in the expected format. → `stale`
   or `condense`
4. **Accumulated caution.** Claude follows recorded cautions closely, so each one that
   outlives its reason or lacks a scope holds back routine work, and a general "act
   freely" note doesn't undo them.
   - A caution whose reason no longer holds (a fixed bug, an ended freeze, a retired tool);
     confirm against the repo. → `remove`
   - An absolute rule without its scope, reason, or exception in the same sentence; an
     exception noted elsewhere barely helps. → `rewrite`
   - An approval rule broader than the actions it was meant for. → `rewrite`, naming the
     exact actions
   Cautions about destructive, irreversible, or outward-facing actions and secrets are
   deliberate: report a missing scope or reason as a judgment call, never `remove` them.
5. **Old-model workarounds.** Notes compensating for behavior current models no longer
   have: "always double-check", "explain your reasoning", "don't narrate", "minimize tool
   calls", emphasis like IMPORTANT or MUST (https://claude.dev/blog/unhobbling-agent-harnesses/).
   Concrete steps such as an exact test command are not this. → `remove` or `rewrite`
6. **Contradictions** between memory files, or between memory and `CLAUDE.md`. Name both
   sides. If one is clearly outdated, mark it `stale`; otherwise it's a judgment call.
7. **Wrong home.** Memory is personal, machine-local, and read only by the main session, not
   by subagents. A rule the whole team needs belongs in `CLAUDE.md` or `.claude/rules/`, a
   multi-step procedure in a skill, a rule that must hold every time in a hook. Moving it
   changes files outside memory, so report it as a judgment call with the target.

For each finding record the file, the quoted text, the item number, one line of why, and the
action — or none for a judgment call, which is reported but never applied.

## Report and apply

Report in the conversation, grouped by file, most consequential first, with a one-line count
of clean files. Quote the full current text of anything an action would change or delete:
with no git history, the report is the only record of it.

If no finding carries an action, stop. Otherwise ask with `AskUserQuestion`, one question
headed "Apply fixes?", with two options: "Apply the fixes" (recommended) and "No, report
only".

If the user applies them, apply exactly the actioned findings and edit only files in the
memory directory. `merge` keeps one file with the combined content, removes the other, and fixes
`MEMORY.md`. Afterwards list each edited or deleted file by path and any finding skipped with
the reason, and note that the changes take effect in new sessions.
