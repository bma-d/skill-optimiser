#!/usr/bin/env bash
# Usage: backup.sh <skill_path>
# Backs up a skill folder to ~/.claude/.backup/{skill-name}-backup-{timestamp}
set -euo pipefail

skill_path="${1:?Usage: backup.sh <skill_path>}"
skill_name="$(basename "$skill_path")"
ts="$(date +%y%m%d-%H%M%S)"
backup_dir="$HOME/.claude/.backup/${skill_name}-backup-${ts}"

mkdir -p "$backup_dir"
cp -r "$skill_path"/* "$backup_dir"/
echo "$backup_dir"
