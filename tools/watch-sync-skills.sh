#!/usr/bin/env bash
#
# Watches ~/Projects/claude_skill for file changes and mirrors every
# top-level skill folder (any dir containing SKILL.md) into the
# vn_bombtank_client project's .claude/skills directory.
# Run manually in a terminal while editing skills; Ctrl+C to stop.
# Requires fswatch: brew install fswatch

set -uo pipefail

SOURCE_ROOT="$HOME/Projects/claude_skill"
DEST_ROOT="$HOME/Projects/vn_bombtank_client/.claude/skills"

if ! command -v fswatch >/dev/null 2>&1; then
    echo "fswatch chua duoc cai. Chay: brew install fswatch" >&2
    exit 1
fi

sync_skills() {
    local timestamp
    timestamp=$(date +"%H:%M:%S")

    for src in "$SOURCE_ROOT"/*/; do
        [ -f "$src/SKILL.md" ] || continue
        local name dst
        name=$(basename "$src")
        dst="$DEST_ROOT/$name"

        mkdir -p "$dst"
        if rsync -a --delete "$src" "$dst/"; then
            echo -e "[$timestamp] \033[32mDa sync: $name\033[0m"
        else
            echo "[$timestamp] Loi sync $name" >&2
        fi
    done
}

echo -e "\033[36mDang chay sync lan dau...\033[0m"
sync_skills

echo -e "\033[36mDang theo doi thay doi trong $SOURCE_ROOT (Ctrl+C de dung)...\033[0m"

# -o: goi 1 su kien sau moi batch thay doi (debounce theo -l)
# -l 1.5: gom cac thay doi lien tiep trong 1.5s truoc khi bao
fswatch -o -r -l 1.5 "$SOURCE_ROOT" | while read -r _; do
    sync_skills
done
