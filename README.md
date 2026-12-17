# ai-config

Instructions, skills, and setup scripts for AI tools, one directory per tool.
Personal machine settings (such as Claude Code's `settings.json`) live in a separate
private dotfiles repository.

## claude/

- `CLAUDE.md`: personal rules for every project, never copied into one.
- `rules/`: rules for every project that `setup-project` also copies verbatim into
  projects others work on. A rule goes here when collaborators should follow it too.
- `skills/`: user-level skills.
- `web/setup.sh`: setup script for Claude Code on the web; paste it into the
  environment settings. It fetches `CLAUDE.md` and `rules/` from this repository.

On a local machine, symlink `CLAUDE.md`, `rules/`, and each skill directory into
`~/.claude` (`~/.claude/CLAUDE.md`, `~/.claude/rules`, `~/.claude/skills/<name>`) so
edits here take effect directly. After changing `rules/`, rerun `setup-project` in
projects that copied them.
