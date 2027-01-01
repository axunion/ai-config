# ai-config

Instructions, skills, and setup scripts for AI tools, one directory per tool.
Personal machine settings (such as Claude Code's `settings.json`) live in a separate
private dotfiles repository.

## claude/

- `CLAUDE.md`: personal rules for every project, never copied into one. A rule goes
  here only when changing it leaves a project's code and history unaffected.
- `plugins/axu/`: the `axu` plugin, listed in `.claude-plugin/marketplace.json` at the
  repository root. It has its own directory so that installing it doesn't also ship the
  personal `CLAUDE.md`. Its `setup-project` skill keeps the conventions that shape a
  project's code and history in `assets/rules/` and copies them verbatim into each
  project, so every machine and collaborator works from the project's own copy.
- `web/setup.sh`: setup script for Claude Code on the web; paste it into the
  environment settings. It fetches `CLAUDE.md` from this repository.

### Install the plugin

In Claude Code:

```
/plugin marketplace add axunion/ai-config
/plugin install axu@axunion
```

Then run `/axu:setup-project` in a project. The manifests set no `version`, so every
commit counts as an update. Auto-update is off by default for this marketplace; turn it
on in `/plugin` under Marketplaces.

Claude Code on the web doesn't load plugins installed on a computer; add it to the
claude.ai account at https://claude.ai/customize/plugins instead.

### Set up a machine

A plugin can't carry an always-loaded `CLAUDE.md`, so clone this repository and symlink
the file, which lets edits here take effect directly:

```sh
git clone git@github.com:axunion/ai-config.git ~/dev/projects/ai-config
cd ~/dev/projects/ai-config
mkdir -p ~/.claude
ln -s "$PWD/claude/CLAUDE.md" ~/.claude/CLAUDE.md
```

`ln -s` refuses to replace an existing file; move one aside first if it is there.
`settings.json` and the status line come from the dotfiles repository.

To work on the plugin, add the clone as the marketplace instead of the GitHub
repository (`/plugin marketplace add ~/dev/projects/ai-config`). It then loads in place,
and `/reload-plugins` picks up edits.

### After changing setup-project's rules

Copy a changed `commits.md`, `docs.md`, or `language.md` into this repository's own
`.claude/rules/`. In other projects, update the plugin and rerun `setup-project` when you
next work on them; the diff of `.claude/rules/` shows what changed.
