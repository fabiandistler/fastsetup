#!/usr/bin/env bash
# Modern Development Tools Setup - 2025 Edition
# Installs modern CLI tools for enhanced productivity
set -Eeuo pipefail

echo "Installing modern development tools..."

# Ensure cargo/rust is available for some tools
if ! command -v cargo &> /dev/null; then
    echo "Installing Rust (needed for some tools)..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

# Add cargo to PATH for current session
export PATH="$HOME/.cargo/bin:$PATH"

# eza - modern replacement for ls
echo "Installing eza (modern ls)..."
cargo install eza

# zoxide - smarter cd command
echo "Installing zoxide (smart cd)..."
curl -sS https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | bash

# starship - modern, fast prompt
echo "Installing starship (modern prompt)..."
curl -sS https://starship.rs/install.sh | sh -s -- -y

# atuin - magical shell history
echo "Installing atuin (shell history)..."
curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh

# bat (already installed via apt, but ensure latest version)
# Ubuntu repos have it, but as 'batcat'
if ! command -v bat &> /dev/null && command -v batcat &> /dev/null; then
    mkdir -p ~/.local/bin
    ln -sf "$(which batcat)" ~/.local/bin/bat
fi

# delta - better git diff
echo "Installing delta (better git diff)..."
cargo install git-delta

# lazygit - terminal UI for git
echo "Installing lazygit..."
LAZYGIT_VERSION=$(curl -s "https://api.github.com/repos/jesseduffield/lazygit/releases/latest" | grep -Po '"tag_name": "v\K[^"]*')
curl -Lo lazygit.tar.gz "https://github.com/jesseduffield/lazygit/releases/latest/download/lazygit_${LAZYGIT_VERSION}_Linux_x86_64.tar.gz"
tar xf lazygit.tar.gz lazygit
sudo install lazygit /usr/local/bin
rm lazygit lazygit.tar.gz

# bottom (btop alternative, if btop wasn't installed)
echo "Installing bottom (btop)..."
cargo install bottom

# dust - better du
echo "Installing dust (better du)..."
cargo install du-dust

# procs - modern ps
echo "Installing procs (modern ps)..."
cargo install procs

# sd - modern sed
echo "Installing sd (modern sed)..."
cargo install sd

# tealdeer - fast tldr client
echo "Installing tealdeer (tldr)..."
cargo install tealdeer
tldr --update

# tokei - code statistics
echo "Installing tokei (code stats)..."
cargo install tokei

# hyperfine - command benchmarking
echo "Installing hyperfine (benchmarking)..."
cargo install hyperfine

# mise - modern version manager (replaces asdf, nvm, pyenv, rbenv, etc.)
echo "Installing mise (universal version manager)..."
curl https://mise.run | sh
echo 'eval "$(~/.local/bin/mise activate bash)"' >> ~/.bashrc

# direnv - load/unload environment based on directory
echo "Installing direnv..."
curl -sfL https://direnv.net/install.sh | bash

# GitHub Copilot CLI (if gh is available)
if command -v gh &> /dev/null; then
    echo "Installing GitHub Copilot CLI..."
    gh extension install github/gh-copilot || true
fi

# Configure tools
echo "Configuring modern tools..."

# Configure starship
mkdir -p ~/.config
cat > ~/.config/starship.toml <<'EOF'
# Starship configuration - 2025 edition
# Modern, fast, and informative prompt

format = """
[╭─](bold green)$username$hostname$directory$git_branch$git_status$python$nodejs$rust$golang$java
[╰─](bold green)$character"""

[character]
success_symbol = "[➜](bold green)"
error_symbol = "[✗](bold red)"

[username]
style_user = "bold blue"
style_root = "bold red"
format = "[$user]($style) "
disabled = false
show_always = true

[hostname]
ssh_only = false
format = "on [$hostname](bold yellow) "
disabled = false

[directory]
truncation_length = 3
truncate_to_repo = true
format = "in [$path]($style)[$read_only]($read_only_style) "
style = "bold cyan"

[git_branch]
symbol = " "
format = "on [$symbol$branch]($style) "
style = "bold purple"

[git_status]
format = '([\[$all_status$ahead_behind\]]($style) )'
style = "bold red"

[python]
symbol = " "
format = '[${symbol}${pyenv_prefix}(${version} )(\($virtualenv\) )]($style)'
style = "bold yellow"
pyenv_version_name = false

[nodejs]
symbol = " "
format = "via [$symbol($version )]($style)"
style = "bold green"

[rust]
symbol = " "
format = "via [$symbol($version )]($style)"
style = "bold orange"

[golang]
symbol = " "
format = "via [$symbol($version )]($style)"
style = "bold cyan"

[java]
symbol = " "
format = "via [$symbol($version )]($style)"
style = "bold red"

[docker_context]
symbol = " "
format = "via [$symbol$context]($style) "
style = "bold blue"

[conda]
symbol = " "
format = "[$symbol$environment]($style) "
style = "bold green"
EOF

# Configure delta (git diff)
cat >> ~/.gitconfig <<'EOF'

[core]
    pager = delta

[interactive]
    diffFilter = delta --color-only

[delta]
    navigate = true
    light = false
    line-numbers = true
    side-by-side = true

[merge]
    conflictstyle = diff3

[diff]
    colorMoved = default
EOF

# Configure direnv
cat >> ~/.bashrc <<'EOF'

# Load direnv
eval "$(direnv hook bash)"
EOF

# Add useful aliases
ALIASES="
# Modern tool aliases - Added by fastsetup
alias ls='eza --icons --group-directories-first'
alias ll='eza -la --icons --group-directories-first'
alias lt='eza --tree --level=2 --icons'
alias cat='bat --style=auto'
alias du='dust'
alias ps='procs'
alias cd='z'  # Use zoxide for smart cd
alias find='fd'
alias grep='rg'
alias top='btop'
alias diff='delta'
alias git-ui='lazygit'

# Git aliases
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git pull'
alias gd='git diff'
alias gds='git diff --staged'
alias glog='git log --oneline --graph --decorate'
"

if ! grep -q "Modern tool aliases - Added by fastsetup" ~/.bashrc 2>/dev/null; then
    echo "$ALIASES" >> ~/.bashrc
fi

# Add zoxide init
if ! grep -q "zoxide init" ~/.bashrc 2>/dev/null; then
    echo 'eval "$(zoxide init bash)"' >> ~/.bashrc
fi

# Add starship init
if ! grep -q "starship init" ~/.bashrc 2>/dev/null; then
    echo 'eval "$(starship init bash)"' >> ~/.bashrc
fi

# Add atuin init
if ! grep -q "atuin init" ~/.bashrc 2>/dev/null; then
    echo 'eval "$(atuin init bash)"' >> ~/.bashrc
fi

# Create fd ignore file
cat > ~/.fdignore <<'EOF'
.git/
node_modules/
.venv/
__pycache__/
*.pyc
.DS_Store
EOF

# Create ripgrep config
mkdir -p ~/.config/ripgrep
cat > ~/.config/ripgrep/ripgreprc <<'EOF'
# Ripgrep configuration
--smart-case
--hidden
--glob=!.git/*
--glob=!node_modules/*
--glob=!.venv/*
--glob=!__pycache__/*
EOF

echo 'export RIPGREP_CONFIG_PATH="$HOME/.config/ripgrep/ripgreprc"' >> ~/.bashrc

echo ""
echo "Modern development tools installed!"
echo ""
echo "Installed tools:"
echo "  - eza: Modern ls replacement"
echo "  - zoxide: Smart cd (learns your habits)"
echo "  - starship: Beautiful, fast prompt"
echo "  - atuin: Magical shell history"
echo "  - delta: Better git diff"
echo "  - lazygit: Terminal UI for git"
echo "  - bottom/btop: Modern system monitor"
echo "  - dust: Better du"
echo "  - procs: Modern ps"
echo "  - sd: Modern sed"
echo "  - mise: Universal version manager"
echo "  - direnv: Directory-based environments"
echo ""
echo "Aliases added:"
echo "  ls → eza (with icons)"
echo "  cat → bat (syntax highlighting)"
echo "  cd → z (smart jumping)"
echo "  And many more!"
echo ""
echo "Please reload your shell or run: source ~/.bashrc"
echo ""
echo "Tip: Use 'z <directory>' to jump to frequently used directories!"
echo "Tip: Press Ctrl+R for enhanced history search with atuin!"
