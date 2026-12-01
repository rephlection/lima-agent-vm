#!/bin/bash
exec > >(tee -a /tmp/bootstrap-user.log) 2>&1

echo "Starting user provisioning"

set -euxo pipefail

mkdir -p ~/.zshrc.d
mkdir -p ~/.local/bin

cat > ~/.zshrc.d/ssh-agent.zsh <<'EOF'
if [ -S /run/host-services/ssh-auth.sock ]; then
    export SSH_AUTH_SOCK=/run/host-services/ssh-auth.sock
fi
EOF

# starship
curl -sS https://starship.rs/install.sh \
	| sh -s -- -y -b ~/.local/bin

# rust
curl https://sh.rustup.rs -sSf \
	| sh -s -- -y
source ~/.cargo/env

# nvm/node
NVM_VERSION="0.40.8"
NODE_VERSION="24"
echo "BEGIN INSTALLING NVM"
curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/v${NVM_VERSION}/install.sh" \
	| bash >/dev/null
source ~/.nvm/nvm.sh
nvm install $NODE_VERSION
nvm alias default $NODE_VERSION
nvm use default
echo "END INSTALLING NVM"

grep -qxF 'source ~/dotfiles/.zshrc' ~/.zshrc || echo 'source ~/dotfiles/.zshrc' >> ~/.zshrc

CODEX_VERSION="0.172.0"
mkdir -p "$HOME/.codex"
curl -fsSL "https://chatgpt.com/codex/install.sh" \
    | CODEX_NON_INTERACTIVE=1 sh -s -- --release "$CODEX_VERSION"
install -m 600 "$HOME/dotfiles/.codex/config.toml" "$HOME/.codex/config.toml"

PI_VERSION="1.7.0"
mkdir -p "$HOME/.pi/agent"
curl -fsSL "https://pi.dev/install.sh" \
    | sed "s|\"\$PI_INSTALLER_API_BASE/latest\"|\"\$PI_INSTALLER_API_BASE/$PI_VERSION\"|" \
    | sh
install -m 600 "$HOME/dotfiles/.pi/agent/settings.json" "$HOME/.pi/agent/settings.json"

CLAUDE_CODE_VERSION="2.1.332"
mkdir -p "$HOME/.claude"
curl -fsSL "https://claude.ai/install.sh" \
    | bash -s -- "$CLAUDE_CODE_VERSION"
install -m 600 "$HOME/dotfiles/.claude/settings.json" "$HOME/.claude/settings.json"

# GitHub release for the Debian ARM64 VM configured in lima.yaml.
AGY_VERSION="1.5.18"
AGY_SHA256="97799abac91ba0b29b77598b62f903b866461da17680263a182fef2cb796ab0d"
(
    AGY_TMP_DIR=$(mktemp -d)
    trap 'rm -rf "$AGY_TMP_DIR"' EXIT
    curl -fsSL "https://github.com/google-antigravity/antigravity-cli/releases/download/${AGY_VERSION}/agy_cli_linux_arm64.tar.gz" \
        -o "$AGY_TMP_DIR/agy.tar.gz"
    printf '%s  %s\n' "$AGY_SHA256" "$AGY_TMP_DIR/agy.tar.gz" | sha256sum -c -
    tar -xzf "$AGY_TMP_DIR/agy.tar.gz" -C "$AGY_TMP_DIR" antigravity
    install -m 755 "$AGY_TMP_DIR/antigravity" "$HOME/.local/bin/agy"
)

# DOTFILES="$HOME/dotfiles"

# for file in .zshrc ; do
#     if [ -e "$HOME/$file" ] || [ -L "$HOME/$file" ]; then
#         rm "$HOME/$file"
#     fi
# 
#     ln -s "$DOTFILES/$file" "$HOME/$file"
# done

echo "Finished user provisioning"
