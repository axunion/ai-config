# ai-config

Instructions, skills, and setup scripts for AI tools, one directory per tool.
Personal machine settings (such as Claude Code's `settings.json`) live in a separate
private dotfiles repository.

## claude/

- `CLAUDE.md`: global rules for every project.
- `skills/`: user-level skills.
- `web/setup.sh`: setup script for Claude Code on the web; paste it into the
  environment settings. It fetches `CLAUDE.md` from this repository.

Link them into `~/.claude`:

```sh
ln -s "$PWD/claude/CLAUDE.md" ~/.claude/CLAUDE.md
mkdir -p ~/.claude/skills
for s in claude/skills/*/; do ln -s "$PWD/$s" ~/.claude/skills/; done
```
