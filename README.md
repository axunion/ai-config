# ai-config

Instructions, skills, and setup scripts for AI tools, one directory per tool.
Personal machine settings (such as Claude Code's `settings.json`) live in a separate
private dotfiles repository.

## claude/

- `CLAUDE.md`: personal rules for every project, never copied into one. A rule goes
  here only when changing it leaves a project's code and history unaffected.
- `skills/`: user-level skills. `setup-project` keeps the conventions that shape a
  project's code and history in `references/rules/` and copies them verbatim into each
  project, so every machine and collaborator works from the project's own copy.
- `web/setup.sh`: setup script for Claude Code on the web; paste it into the
  environment settings. It fetches `CLAUDE.md` from this repository.

### Set up a machine

Clone this repository and symlink its files into `~/.claude`, so edits here take effect
directly:

```sh
git clone git@github.com:axunion/ai-config.git ~/dev/projects/ai-config
cd ~/dev/projects/ai-config
mkdir -p ~/.claude/skills
ln -s "$PWD/claude/CLAUDE.md" ~/.claude/CLAUDE.md
# Rerun this line after adding a skill.
for d in claude/skills/*/; do ln -sfn "$PWD/${d%/}" ~/.claude/skills/; done
```

`ln -s` refuses to replace an existing file; move one aside first if it is there.
`settings.json` and the status line come from the dotfiles repository.

### After changing setup-project's rules

Rerun `setup-project` in a project when you next work on it; the diff of its
`.claude/rules/` shows what changed.
