#!/bin/bash
# Setup script for the Claude Code on the web environment (claude.ai/code).
# Paste this whole file into the environment settings. CLAUDE.md is fetched from this
# public repository, so it stays in sync without a copy here. Project conventions come
# with each repository's own .claude/rules/.
set -euo pipefail

NODE_MAJOR=26
PNPM_MAJOR=12

npm install -g --prefix /opt/tools "node@${NODE_MAJOR}" "pnpm@${PNPM_MAJOR}"

for c in node pnpm; do
  cur="$(command -v "$c" || true)"
  dir="${cur:+$(dirname "$cur")}"
  ln -sf "/opt/tools/bin/$c" "${dir:-/usr/local/bin}/$c"
done
hash -r

[[ "$(node -v)" == v${NODE_MAJOR}.* && "$(pnpm -v)" == ${PNPM_MAJOR}.* ]]

# The preinstalled browsers rarely match the project's Playwright version, so fetch the
# build that version expects. The pinned CLI lives in node_modules, hence the install.
# The script runs in the directory that holds the repository checkouts, not inside one,
# so look for Playwright projects there as well as in the current directory. A failure
# only warns, since aborting under set -e would keep the session from starting.
for dir in . */; do
  pkg="${dir%/}/package.json"
  [[ -f "$pkg" ]] && grep -q '"@\?playwright\(/test\)\?"' "$pkg" || continue
  # set -e is off inside a subshell tested with ||, so chain the steps with &&.
  (
    cd "$dir" &&
      { [[ -d node_modules ]] || pnpm install --frozen-lockfile; } &&
      pnpm exec playwright install --with-deps chromium
  ) || echo "warning: Playwright setup failed in ${dir}; install it manually in the session" >&2
done

mkdir -p "$HOME/.claude"
# Only the language setting is mirrored from the personal settings.json.
echo '{ "language": "Japanese" }' > "$HOME/.claude/settings.json"
# A failed fetch only warns, so the session still starts without the global CLAUDE.md.
curl -fsSL https://codeload.github.com/axunion/ai-config/tar.gz/main |
  tar -xz -C "$HOME/.claude" --strip-components=2 \
    ai-config-main/claude/CLAUDE.md ||
  echo "warning: could not fetch the global CLAUDE.md; the session runs without it" >&2
