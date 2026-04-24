#!/usr/bin/env bash
# Link every skill in this repo into ~/.claude/skills, ~/.codex/prompts,
# and ~/.config/opencode/skills.
# Idempotent: re-run after `git pull` to pick up new skills and prune deleted ones.

set -euo pipefail
shopt -s nullglob

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
CODEX_DIR="${CODEX_PROMPTS_DIR:-$HOME/.codex/skills}"
OPENCODE_DIR="${OPENCODE_SKILLS_DIR:-$HOME/.config/opencode/skills}"

sync_target() {
    local target_dir="$1" label="$2"
    mkdir -p "$target_dir"

    local linked=0 unchanged=0 pruned=0 conflicts=0

    for skill_path in "$REPO_DIR"/*/; do
        local skill="${skill_path%/}"
        [ -f "$skill/SKILL.md" ] || continue

        local name="${skill##*/}"
        local target="$target_dir/$name"

        if [ -L "$target" ]; then
            if [ "$(readlink "$target")" = "$skill" ]; then
                unchanged=$((unchanged + 1))
                continue
            fi
            rm "$target"
        elif [ -e "$target" ]; then
            echo "  ! $name: $target exists and is not a symlink — skipping" >&2
            conflicts=$((conflicts + 1))
            continue
        fi

        ln -s "$skill" "$target"
        linked=$((linked + 1))
    done

    for link in "$target_dir"/*; do
        [ -L "$link" ] || continue
        local resolved
        resolved="$(readlink "$link")"
        case "$resolved" in
            "$REPO_DIR"/*)
                if [ ! -e "$resolved" ]; then
                    rm "$link"
                    pruned=$((pruned + 1))
                fi
                ;;
        esac
    done

    printf '%s: %d linked, %d unchanged, %d pruned' "$label" "$linked" "$unchanged" "$pruned"
    [ "$conflicts" -gt 0 ] && printf ', %d conflicts' "$conflicts"
    printf '\n'
}

uninstall_target() {
    local target_dir="$1" label="$2"
    [ -d "$target_dir" ] || { echo "$label: nothing to do"; return; }

    local removed=0
    for link in "$target_dir"/*; do
        [ -L "$link" ] || continue
        case "$(readlink "$link")" in
            "$REPO_DIR"/*) rm "$link"; removed=$((removed + 1)) ;;
        esac
    done
    echo "$label: removed $removed symlinks"
}

usage() {
    cat <<EOF
Usage: $0 [command]

Commands:
  install    Link all skills into Claude Code, Codex, and opencode dirs (default)
  claude     Link only into \$CLAUDE_SKILLS_DIR (default ~/.claude/skills)
  codex      Link only into \$CODEX_PROMPTS_DIR (default ~/.codex/skills)
  opencode   Link only into \$OPENCODE_SKILLS_DIR (default ~/.config/opencode/skills)
  uninstall  Remove all symlinks from this repo
  help       Show this message

Environment:
  CLAUDE_SKILLS_DIR    Override target dir for Claude Code
  CODEX_PROMPTS_DIR    Override target dir for Codex CLI
  OPENCODE_SKILLS_DIR  Override target dir for opencode
EOF
}

case "${1:-install}" in
    install|all)
        sync_target "$CLAUDE_DIR"   "Claude Code"
        sync_target "$CODEX_DIR"    "Codex CLI"
        sync_target "$OPENCODE_DIR" "opencode"
        ;;
    claude)   sync_target "$CLAUDE_DIR"   "Claude Code" ;;
    codex)    sync_target "$CODEX_DIR"    "Codex CLI" ;;
    opencode) sync_target "$OPENCODE_DIR" "opencode" ;;
    uninstall)
        uninstall_target "$CLAUDE_DIR"   "Claude Code"
        uninstall_target "$CODEX_DIR"    "Codex CLI"
        uninstall_target "$OPENCODE_DIR" "opencode"
        ;;
    -h|--help|help) usage ;;
    *) usage >&2; exit 1 ;;
esac
