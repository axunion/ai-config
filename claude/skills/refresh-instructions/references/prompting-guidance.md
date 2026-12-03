# Claude 5 family prompting guidance — audit checklist source

Condensed from Anthropic's official docs, fetched 2026-11-11:

- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-1
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-opus-5-5
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-sonnet-5-5
- https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-haiku-5-5
- https://platform.claude.com/docs/en/about-claude/models/choosing-a-model
- https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence
- https://code.claude.com/docs/en/model-config and https://code.claude.com/docs/en/sub-agents

The Fable 5.1 and Opus 5.5 guides are deltas on Fable 5 / Opus 5, and the Sonnet 5.5 and Haiku 5.5 guides say prompts for the previous Sonnet/Haiku carry over. The Fable 5.2 guide does not: it says to review system prompts, skills, agent files, and notes written for Fable 5.1 or Opus 5.5 before reusing them. If a finding in this checklist seems out of date, re-fetch the URLs above before relying on it — they are the source of truth, this file is a cache.

## Who reads each file

Several categories below give opposite advice depending on the model, so a finding holds only for the models that actually read the file.

- `CLAUDE.md`, `AGENTS.md`, `.claude/rules`: the main session's model, plus every subagent that doesn't set `omitClaudeMd`. Readers are mixed whenever an agent file pins a different model.
- `.claude/agents/*.md`: Claude Code resolves the model in this order: the per-invocation model, the file's `model:` frontmatter, `CLAUDE_CODE_SUBAGENT_MODEL`, the main session's model.
- `.claude/skills`: the skill's `model:` frontmatter, otherwise the main session's model. A skill with `context: fork` and no `model:` runs on the model of the agent named in its `agent:` field.
- Auto-memory: the main session's model.

The main session's model is the one named in the running session's system prompt. When a model-conditional finding sits in a file with mixed or unknown readers, report it as a judgment call and name the models it holds for.

## 1. Redundant self-verification instructions

Opus 5 "verifies its work without being told to," and Claude Code's model docs say of Fable: "Skip the verification reminders: it verifies its own work with less prompting." Instructions like *"always verify your work,"* *"include a final verification step for any non-trivial task,"* *"use a subagent to verify,"* *"double-check your answer,"* *"re-verify before responding"* compound with behavior these models already have — they add token cost without improving quality. Legacy harness scaffolding that adds a separate verification step falls in the same bucket. Applies to: Fable and Opus readers.

**Exceptions** — not this pattern, don't flag:
- Domain-specific verification with concrete steps (e.g. "run the test suite," "confirm the migration applied to local D1") — that's a specific procedure, not a generic "please double-check yourself" instruction.
- Long-running task prompts that set up periodic checking against a spec with fresh-context verifier subagents (e.g. "every [X interval], verify your work with subagents against the specification"). The Fable 5 guide recommends this for long runs; the anti-pattern is the generic, every-task verify step.
- Files read by Sonnet 5.5 or Haiku 5.5, especially at `low` effort. Both guides say the model can report a change as done without running a check that exercises it, and both recommend adding a paragraph that requires a real test, type-check, or build before reporting done.

## 2. Reasoning-echo and thinking-control instructions

- **Reasoning echo.** Anything telling the model to "explain your reasoning," "show your thinking," "walk through your reasoning step by step" in the *response itself* (not in a structured thinking block) can be declined with the `reasoning_extraction` refusal category — on every Fable model, Opus 5.5, and Sonnet 5.5. Server-side fallback does not retry these declines. If the product needs reasoning visibility, the fix is reading summarized `thinking` blocks, not asking the model to restate them in prose. Action: **remove**.
- **"Think carefully before answering."** On Opus 5.5 and Fable 5.2 thinking is always on and the model decides how much to think; effort is the control. The Opus 5.5 guide recommends removing such lines (replies start sooner, no clear quality loss). That evidence comes from chat system prompts, so in agentic instruction files treat it as a candidate, not a certainty. Exception: the Sonnet 5.5 guide recommends adding "Think the problem through before you answer." for multistep tasks under structured outputs, where the model may skip thinking. Action: **remove** candidate.
- **"Don't think" / "answer directly without deliberating."** Thinking can't be disabled on Opus 5.5 or Fable 5.2, and on Fable 5.2, Sonnet 5.5, and Haiku 5.5 these lines don't stop thinking at `medium` effort and above. On Opus 5 and Sonnet 5.5 they increased internal-tag leakage. The fix is lowering effort. Action: **remove**.
- **"Treat that answer as done."** The Opus 5.5 guide suggests lines like this to cut thinking on follow-ups. On Fable 5.2 they make the model much less likely to point out mistakes in its earlier answers. Applies to: Fable 5.2 readers, where re-examination is wanted. Action: **remove** candidate.

## 3. Over-enumerated behavior lists

Both model lines have strong instruction-following: "you can steer most behaviors with a brief instruction rather than enumerating each behavior by name." A rule/skill file that lists many individual "don't do X," "don't do Y," "don't do Z" bullets attempting to cover every case is a candidate for condensing into one or two steering sentences — not necessarily wrong, but often compressible without losing effect. Flag as "condense candidate," not as an error.

**Exception**: lists that name *specific, concrete* patterns are the form the newer guides recommend, not this anti-pattern — e.g. frontend styles to avoid (Opus 5.5: a general "avoid a generic look" just swaps one default for another), the specific kinds of early stop to avoid (Opus 5.5), the specific extras to leave out of a change (Fable 5.1), or the exact actions an approval rule covers (Fable 5.2, see category 9). Flag only generic or redundant don't-lists.

## 4. Outdated model-specific workarounds and assumptions

Look for:
- Hard-coded old model names/versions (Opus 4.x, Sonnet 4, and now also Opus 5 / Fable 5 / Fable 5.1) used as a *reason* for a workaround, where the workaround's premise may no longer hold.
- **Effort assumptions** carried over from another model. Effort level names don't correspond to the same amount of thinking across models, and the Fable 5.2 guide says to rerun the effort sweep rather than carry over a Fable 5.1 or Opus 5.5 setting. API defaults: `high` on Fable 5.2, Fable 5.1, Opus 5, and Sonnet 5.5; `medium` on Opus 5.5 and Haiku 5.5. Claude Code applies its own default of `medium` on Fable 5.2, Opus 5.5, Sonnet 5.5, and Haiku 5.5. On Fable 5.2 most of the capability gain is already present at `high`, and Opus 5.5 at `medium` matches or beats Opus 5 at `high`, so a pinned `xhigh`/`max` should be backed by a measured gain. Action: **rewrite** (re-sweep, don't carry over).
- **Narration suppression.** Anti-narration rules were written for Opus 5, which announces before tool calls and narrates heavily. The newer models differ:
  - Fable 5.1 and Sonnet 5.5: their guides say to remove lines like "hold all findings for the final response." Action: **remove**.
  - Fable 5.2 sometimes writes little user-facing text during long runs of tool calls, so suppression makes long turns silent. Opus 5.5 writes short progress updates by default. For both, the guides' lever is to describe the cadence you want (one line of intent up front, brief updates, a recap at the end) rather than to forbid narration. Action: **rewrite** blanket suppression into a cadence description.
- **Anti-formatting rules and hard style limits** ("don't use bullets/headers/bold," "one instruction per sentence, in 20 words or fewer"). The first kind was written for models that over-formatted; Fable 5.1 leans the other way. The second makes Fable 5.2's prose choppy. Replace them with a rule for when formatting helps, or remove them. The evidence is from chat, so treat this as a candidate in agentic files. Action: **rewrite**.
- **"Minimize tool calls."** The Sonnet 5.5 guide says to remove this language. Action: **remove**.
- **Find-time filtering in review prompts** ("only report high-severity issues," "be conservative"). Opus 5 follows these literally and reports less. The guide recommends asking for everything and filtering in a separate pass. Ordering findings by severity and scoping the review to the diff are not this pattern. Action: **rewrite**.
- **Vision prompt hacks** (odd cropping/rotation instructions, "look very carefully because you might misread this"). Opus 5.5 and Fable 5.1 read charts and screenshots substantially better; re-validate these. Crop/zoom *tools* and higher-resolution inputs are still recommended by the Opus 5.5, Fable 5.1, and Sonnet 5.5 guides — don't flag those.

## 5. Duplication with the harness's own default system prompt

Claude Code's system prompt now carries some general best-practice instructions itself. If a project's `CLAUDE.md`/`AGENTS.md`/rules restate one near-verbatim, it's duplication (wasted tokens, and a second source of truth to keep in sync) — flag it as a condense/remove candidate.

Don't work from a fixed list. Compare against the system prompt visible in the running session:
1. Flag only text you can actually find, near-verbatim, in that system prompt. Quote the matching harness line in the finding.
2. Output styles and other settings can replace default sections, so a rule *missing* from what you see isn't proof the default lacks it — and a rule you can't find isn't a finding.
3. Snippets the official guides recommend *adding* to a prompt (the Opus 5 scope paragraph "Deliver what was asked, at the scope intended…", Fable 5's "Don't add features, refactor…", Fable 5.2's "This codebase is yours…" ownership sentence and its "Communicating clearly" block, the Sonnet 5.5 / Haiku 5.5 "Keep working until everything the user asked for is done" block) are legitimate project content unless the harness actually carries them.

Seen in the Claude Code system prompt as of 2026-11-11 (re-check; this drifts): "When you have enough information to act, act. Do not re-derive facts…"; "Report outcomes faithfully: if tests fail, say so with the output…"; confirming before hard-to-reverse or outward-facing actions; the Fable 5.2 guide's "Finishing work" block (work through ordinary obstacles, leave deliberate blockers alone); the `<pasted_content>` handling note; and the auto-memory rules (one fact per file, update rather than duplicate, delete wrong memories, question whether a recorded caution's reason still holds).

**Do not flag** project-specific customization even if it overlaps in spirit (naming conventions, commit message format, domain-specific scope rules, stack-specific patterns) — only flag near-verbatim restatements of generic model-behavior guidance.

## 6. Contradictions and staleness (general hygiene, not model-specific)

- Broken `@import` references (file doesn't exist).
- References to files, functions, or conventions that no longer exist in the codebase.
- Two instruction files giving contradictory guidance on the same topic.
- Fable 5.2's ownership sentence ("This codebase is yours: what it's for and how it's built are your call…") alongside a minimal-change scope rule. The guide says a scope rule elsewhere does not cancel the sentence, and that it should be left out where the user wants minimal change, so the two together are a contradiction to report as a judgment call.

## 7. Memory hygiene (for the auto-memory system)

The Fable 5 guide's own recommended memory-system prompt says: *"Record corrections and confirmed approaches alike... don't save what the repo or chat history already records; update an existing note rather than creating a duplicate; delete notes that turn out to be wrong."* Apply the same standard when auditing `MEMORY.md` and individual memory files:
- Stale project-state snapshots (dates/decisions clearly superseded).
- Duplicate or near-duplicate entries across memory files.
- Memories recording a workaround for a model quirk that no longer applies (e.g. a phrasing trick to stop an old model from over-verifying — now moot).
- Recorded cautions and limitations. Memory is where category 9 accumulates fastest, so run that category over every memory file.

## 8. Procedural steps restated as a checklist (single-file duplication)

Not from the official docs directly, but follows from the same principle as #3 (strong instruction-following models don't need an instruction stated twice to follow it). Watch for a skill or rule file that states a workflow once as an ordered "do these steps in order" procedure, then restates the same items again later in the file as a bullet/checklist recap covering the identical ground. This duplicates token cost and gives two sources of truth to keep in sync when the workflow changes. Recommended action: **condense** to a single representation — either the steps or the checklist, not both (a checklist referenced *from* the steps, e.g. "see the checklist above before reporting," is fine; a full second restatement of the same items is the pattern to flag).

## 9. Accumulated caution

Fable 5.2 follows cautions closely and applies rules as written. Cautious lines that pile up in memory, notes, and instruction files make it ask for approvals it doesn't need or hold back routine work, most visibly where several agents work together. In one of the guide's tests Fable 5.1 and Opus 5.5 retried where Fable 5.2 held back. In the guide's tests a single "never retry" note among twelve cut retries after a busy tool from nearly always to about 4 in 10, and a general "act more freely" instruction changed nothing. Applies to: Fable 5.2 readers, except the first bullet, which is stale for every reader. Look for:

- **Cautions whose reason no longer holds** (a workaround for a fixed bug, a freeze that ended, a warning about a tool no longer in use). Confirm against the current state of the project before flagging. Action: **remove**.
- **Absolute rules with no scope, reason, or exception** ("never retry," "never touch X"). A separate line elsewhere granting the exception barely helps: under a "never" rule the model took an already-approved step in about 1 of 10 tries, versus about 9 of 10 when the rule itself said to get a go-ahead first. Action: **rewrite** so the rule states its scope, its reason, and its exception in its own sentence.
- **Over-broad approval rules.** A rule requiring approval for "sending messages to people outside this conversation" made the model hold back about half of its routine messages to colleagues. Action: **rewrite** to name the exact actions covered, and to name the steps that need no approval (retries only for calls that are safe to repeat).
- **Blanket stop lines** attached by reviewer agents or copied between agent files ("stop at the first error"). Action: **rewrite** to the case they were meant for.

**Exception**: guardrails on destructive, irreversible, or outward-facing actions and on secrets are there on purpose. Never mark them `remove`. If one lacks a scope or reason, report it as a judgment call and leave the wording to the user.

## 10. Delegation and model/effort assignment

Read the `model:` and `effort:` frontmatter of agent and skill files along with their text. Anthropic's model-selection docs place the models as: Fable 5.2 for the most demanding reasoning and long-horizon agentic work, Opus 5.5 as the default for most workloads and complex agentic coding, Sonnet 5.5 for everyday coding and agent work, Haiku 5.5 for lowest latency and price and high-volume work with checkable outputs. They also say tuning effort is often a better lever than switching models. Look for:

- **Standing instructions to delegate** ("always use subagents for…," "spawn an agent for every…") in system prompts, skills, and agent files. Fable 5.2 delegates readily where prompts invite it, and subagents can dominate session cost. In Anthropic's measurements delegation came out ahead only for routine work with a long cost tail and for work larger than one context window; for a single dependent chain the orchestrator's model alone at lower effort came out ahead. Action: **remove** candidate, unless the delegated work fits one of those two cases.
- **Token budgets written into prompt text.** A large stated budget makes Fable 5.2 spend more; removing it lowered cost at equivalent performance. This is about prose in prompts, not the API's task-budget feature. Action: **remove**.
- **Superseded model pins.** A full model ID for a superseded model (`claude-opus-4-*`, `claude-fable-5-1`, …) in `model:`. Aliases (`fable`, `opus`, `sonnet`, `haiku`, `inherit`) track the current model. Changing the pin changes the agent's behavior and cost, so report it as a judgment call naming the alias that would replace it.
- **`haiku` pinned on work that needs judgment** (review, defect finding, design). On Anthropic's defect-search benchmark, orchestrators with Sonnet 5.5 subagents scored F1 0.83 and with Haiku 5.5 subagents 0.68–0.72, at roughly a third to half the cost. Haiku fits short, well-specified, checkable tasks. Report as a judgment call with the trade-off, not as an error.
- **`model:` omitted on a subagent that does routine work.** It inherits the main session's model, so on a Fable 5.2 session ($8/$40 per MTok, twice Opus 5.5 and four times Sonnet 5.5) every such subagent runs on Fable. Report as a judgment call naming the cheaper alias that fits the work; `inherit` is right for agents that need the main model's capability.
- **`effort:` pins**, per category 4: a level carried over from another model, or `xhigh`/`max` without a measured gain. Fable 5.2 at `xhigh` and `max`, and Sonnet 5.5 at `max`, sometimes start reviewer subagents on their own, which adds cost on top.

## Recommended action labels

Use one of these per finding:
- **remove** — actively counterproductive now (e.g. generic verification/double-check instruction, reasoning-echo instruction).
- **condense** — not wrong, but a long enumerated list that could become a short steering sentence.
- **rewrite** — the intent is still valid but the phrasing assumes old-model behavior and should be reworded.
- **stale** — factually outdated (broken reference, superseded decision) — a hygiene issue, not a model-specific one.
- **keep** — reviewed, no issue (only report these if the user asks for full coverage, not by default).

A finding reported as a judgment call gets no action label and is never applied.
