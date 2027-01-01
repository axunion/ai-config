# Commits

Commit history is the record an AI reads later to trace what was done and why.

- Work on a branch. Without asking, commit there once a feature is complete and the
  project's checks pass, push it, and open or update its pull request. Open it ready
  for review, not as a draft, unless the work is unfinished.
- Commit or push to the default branch, or merge into it, only when the user asks.
- Make one commit per feature, not per request.
- Keep secrets (`*.key`, `*.pem`, `credentials*`) out of commits.
- Let hooks run on every commit; when one fails, fix the cause and commit again.
- Record follow-up fixes as new commits; amend only when the user asks.

## Message format

Plain prose whose summary line starts with the verb:

```
<summary: imperative mood, ≤70 chars, ends without a period>

<motivation: one sentence, only when not evident from the diff>

- <change bullets: only for 2+ distinct changes>
```

Example summary: `Add retry with backoff to the API client`
