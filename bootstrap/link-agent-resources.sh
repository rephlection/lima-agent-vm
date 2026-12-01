#!/bin/bash
set -euo pipefail

link_resource() {
    local source="$1" target="$2"
    if [[ -L "$target" && "$(readlink -- "$target")" == "$source" ]]; then
        return 0
    fi
    if [[ -e "$target" || -L "$target" ]]; then
        printf 'Keeping existing %s; migrate it before linking to %s\n' "$target" "$source" >&2
        return 0
    fi
    mkdir -p -- "$(dirname -- "$target")"
    ln -sT -- "$source" "$target"
}

dotfiles="$HOME/dotfiles"

if [[ -f "$dotfiles/AGENTS.md" ]]; then
    link_resource "$dotfiles/AGENTS.md" "${CODEX_HOME:-$HOME/.codex}/AGENTS.md"
    link_resource "$dotfiles/AGENTS.md" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/CLAUDE.md"
    link_resource "$dotfiles/AGENTS.md" "$HOME/.gemini/config/AGENTS.md"
    link_resource "$dotfiles/AGENTS.md" "${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}/AGENTS.md"
fi

if [[ -d "$dotfiles/.agents/skills" ]]; then
    # Codex, Antigravity CLI and Pi discover the shared Agent Skills path.
    link_resource "$dotfiles/.agents/skills" "$HOME/.agents/skills"
    link_resource "$dotfiles/.agents/skills" "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills"
fi
