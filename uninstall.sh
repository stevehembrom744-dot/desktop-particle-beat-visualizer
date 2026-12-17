#!/usr/bin/env bash
set -euo pipefail

STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
BACKUP="${1:-}"

if [[ -z "$BACKUP" ]]; then
    BACKUP_NAME="$(find "$STATE_HOME/particle-beat-visualizer/backups" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null | sort | tail -n 1 || true)"
    [[ -n "$BACKUP_NAME" ]] || { printf 'No particle visualizer backup was found.\n' >&2; exit 1; }
    BACKUP="$STATE_HOME/particle-beat-visualizer/backups/$BACKUP_NAME"
fi

[[ -f "$BACKUP/TARGET" ]] || { printf 'Backup folder is missing TARGET: %s\n' "$BACKUP" >&2; exit 1; }
TARGET="$(cat -- "$BACKUP/TARGET")"
[[ -d "$TARGET" ]] || { printf 'Caelestia config folder not found: %s\n' "$TARGET" >&2; exit 1; }

while IFS= read -r saved_file; do
    [[ -f "$saved_file" ]] || continue
    relative_path="${saved_file#"$BACKUP"/}"
    mkdir -p "$TARGET/$(dirname -- "$relative_path")"
    cp -a -- "$saved_file" "$TARGET/$relative_path"
done < <(find "$BACKUP" -type f ! -name TARGET ! -name ABSENT.txt -print)

if [[ -f "$BACKUP/ABSENT.txt" ]]; then
    while IFS= read -r relative_path; do
        [[ -n "$relative_path" ]] && rm -f -- "$TARGET/$relative_path"
    done < "$BACKUP/ABSENT.txt"
fi

printf 'Restored the files saved in:\n  %s\n' "$BACKUP"
printf 'Restart Caelestia with: caelestia shell -r\n'
