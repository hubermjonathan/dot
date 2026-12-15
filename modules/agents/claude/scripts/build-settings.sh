#!/bin/sh
# Claude Code reads one user settings file, so each repo links its part into ~/.claude/settings.d and this
# builds ~/.claude/settings.json from them. It writes the whole file, so a key a repo deletes goes away. A file
# that differs from the last build holds a change made on this machine, such as with /plugin, so it's backed
# up first.
set -e
live=$HOME/.claude/settings.json
last=$HOME/.local/state/dot/claude-settings.json
new=$(mktemp "$live.XXXXXX")
trap 'rm -f "$new"' EXIT
same() { jq -en --slurpfile a "$1" --slurpfile b "$2" '$a == $b' >/dev/null 2>&1; }
jq -s 'reduce .[] as $f ({}; . * $f)' "$HOME"/.claude/settings.d/*.json >"$new"
ref=$last; [ -f "$ref" ] || ref=$new
if [ -e "$live" ] && ! same "$live" "$ref"; then
  bak=$HOME/.dotfiles-backup/agents/settings.json.$(date -u +%Y%m%dT%H%M%S)
  mkdir -p "${bak%/*}"
  [ ! -e "$bak" ]
  cp -L "$live" "$bak"
  echo "backed up $live to $bak"
fi
chmod 644 "$new"
mv -f "$new" "$live"
mkdir -p "${last%/*}"
cp "$live" "$last"
