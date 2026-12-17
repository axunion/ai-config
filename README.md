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

### Set up a machine

Clone this repository and symlink its files into `~/.claude`, so edits here take effect
directly:

```sh
git clone git@github.com:axunion/ai-config.git ~/dev/projects/ai-config
cd ~/dev/projects/ai-config
mkdir -p ~/.claude/skills
ln -s "$PWD/claude/CLAUDE.md" ~/.claude/CLAUDE.md
ln -s "$PWD/claude/rules" ~/.claude/rules
# Rerun this line after adding a skill.
for d in claude/skills/*/; do ln -sfn "$PWD/${d%/}" ~/.claude/skills/; done
```

`ln -s` refuses to replace an existing file; move one aside first if it is there.
`settings.json` and the status line come from the dotfiles repository.

### After changing rules/

Rerun `setup-project` in projects that copied the changed files.
