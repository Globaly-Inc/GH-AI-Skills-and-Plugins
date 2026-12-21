#!/usr/bin/env bash
#
# GlobalyOS Memory: the project label for a folder (default: the current one).
# The main checkout's folder name, so a worktree maps to the same brand as its repo
# (Memory › Connect maps folder names to brands). Used by session-start.sh and the importer.

dir=${1:-$PWD}
common=$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)
if [ -n "$common" ]; then basename "$(dirname "$common")"; else basename "$dir"; fi
