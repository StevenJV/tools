#!/usr/bin/env bash
#
# ClaudeConfig-setup.sh
#
# Points ~/.claude/CLAUDE.md at the copy in this repo, so there is exactly one
# file to maintain. The repo copy is the real file (so GitHub shows its
# content); the global one is a symlink to it.
#
# Usage:
#   ./ClaudeConfig-setup.sh
#
# Run it once after cloning this repo on a new machine. It can live anywhere
# on disk: the link target is worked out from this script's own location, so
# the repo does not have to be at ~/code/tools.
#
# Safe to re-run:
#   - Link already correct: nothing happens.
#   - Link points somewhere else: it is repointed.
#   - A regular file is in the way: it is moved to CLAUDE.md.bak.<timestamp>
#     next to it (never deleted), then the link is created.
#
# Known limitation: the link is absolute, so it only works on the machine
# where this script ran. Re-run the script on each machine.

set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_file="$repo_dir/.claude/CLAUDE.md"
link_dir="$HOME/.claude"
link_path="$link_dir/CLAUDE.md"

if [[ ! -f "$source_file" ]]; then
  echo "Error: $source_file not found. Is this script inside the tools repo?" >&2
  exit 1
fi

mkdir -p "$link_dir"

if [[ -L "$link_path" && "$(readlink "$link_path")" == "$source_file" ]]; then
  echo "Already set up: $link_path -> $source_file"
  exit 0
fi

# ln -sf would silently overwrite a real file, which may hold the only copy of
# someone's global instructions. Move it aside instead.
if [[ -e "$link_path" && ! -L "$link_path" ]]; then
  backup_path="$link_path.bak.$(date +%Y%m%d-%H%M%S)"
  mv "$link_path" "$backup_path"
  echo "Existing file backed up to $backup_path"
fi

# -n stops ln from following an existing link to a directory; -f replaces a
# stale link.
ln -sfn "$source_file" "$link_path"
echo "Linked: $link_path -> $source_file"
