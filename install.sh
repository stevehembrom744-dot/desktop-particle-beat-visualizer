#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
TARGET="${1:-${CAELESTIA_CONFIG_DIR:-$CONFIG_HOME/quickshell/caelestia}}"
PATCH_FILE="$ROOT/patches/caelestia-2.5.0.patch"

fail() {
    printf 'Install stopped: %s\n' "$1" >&2
    exit 1
}

command -v patch >/dev/null 2>&1 || fail "the 'patch' utility is required."
[[ -d "$TARGET" ]] || fail "Caelestia config folder not found at: $TARGET"
TARGET="$(cd -- "$TARGET" && pwd -P)"
[[ -f "$TARGET/shell.qml" ]] || fail "Caelestia config not found at: $TARGET"
[[ -f "$TARGET/modules/background/Visualiser.qml" ]] || fail "Visualiser.qml is missing under: $TARGET"
[[ -f "$TARGET/modules/nexus/pages/WallpaperAndStyle.qml" ]] || fail "WallpaperAndStyle.qml is missing under: $TARGET"
[[ -f "$PATCH_FILE" ]] || fail "the Caelestia 2.5.0 integration patch is missing."

if [[ -f "$TARGET/modules/background/ParticleField.qml" \
   && -f "$TARGET/services/ParticleVisualizerSettings.qml" \
   && -f "$TARGET/modules/background/assets/particle-binary-0.svg" ]] \
   && grep -Fq 'id: particleAppearancePicker' "$TARGET/modules/nexus/pages/WallpaperAndStyle.qml" \
   && grep -Fq 'ParticleVisualizerSettings.particleVisualizerEnabled' "$TARGET/modules/background/Visualiser.qml"; then
    printf 'The particle visualizer already appears to be installed in %s\n' "$TARGET"
    exit 0
fi

if [[ -e "$TARGET/services/ParticleVisualizerSettings.qml" ]]; then
    fail "ParticleVisualizerSettings.qml already exists but the full add-on isn't installed. Back it up and merge it manually before retrying."
fi

if ! patch --dry-run --batch --fuzz=0 -p1 -d "$TARGET" < "$PATCH_FILE" >/dev/null; then
    fail "the config does not match Caelestia Shell v2.5.0. No files were changed; use the matching release or adapt the patch."
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$STATE_HOME/particle-beat-visualizer/backups/$STAMP"
mkdir -p "$BACKUP"
printf '%s\n' "$TARGET" > "$BACKUP/TARGET"
: > "$BACKUP/ABSENT.txt"

FILES=(
    modules/background/Visualiser.qml
    modules/background/ParticleField.qml
    modules/background/assets/particle-glow.svg
    modules/background/assets/particle-snowflake.svg
    modules/background/assets/particle-heart.svg
    modules/background/assets/particle-star.svg
    modules/background/assets/particle-binary-0.svg
    modules/background/assets/particle-binary-1.svg
    modules/nexus/pages/WallpaperAndStyle.qml
    services/ParticleVisualizerSettings.qml
)

for relative_path in "${FILES[@]}"; do
    if [[ -e "$TARGET/$relative_path" || -L "$TARGET/$relative_path" ]]; then
        mkdir -p "$BACKUP/$(dirname -- "$relative_path")"
        cp -a -- "$TARGET/$relative_path" "$BACKUP/$relative_path"
    else
        printf '%s\n' "$relative_path" >> "$BACKUP/ABSENT.txt"
    fi
done

patch --batch --fuzz=0 -p1 -d "$TARGET" < "$PATCH_FILE"
install -D -m 0644 "$ROOT/files/modules/background/ParticleField.qml" "$TARGET/modules/background/ParticleField.qml"
install -D -m 0644 "$ROOT/files/services/ParticleVisualizerSettings.qml" "$TARGET/services/ParticleVisualizerSettings.qml"
for relative_path in \
    particle-glow.svg particle-snowflake.svg particle-heart.svg particle-star.svg \
    particle-binary-0.svg particle-binary-1.svg; do
    install -D -m 0644 "$ROOT/files/modules/background/assets/$relative_path" \
        "$TARGET/modules/background/assets/$relative_path"
done

printf '\nParticle visualizer installed in:\n  %s\n' "$TARGET"
printf 'Backup saved in:\n  %s\n' "$BACKUP"
printf '\nRestart Caelestia with: caelestia shell -r\n'
