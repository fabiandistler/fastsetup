#!/usr/bin/env bash
# WSL Ubuntu Setup - 2025 Edition
# Optimized for data science and software development
set -Eeuo pipefail

# Function to display error message and exit
fail () { echo "$1" >&2; exit 1; }

# Ensure the script is run as root using sudo
if [[ $(id -u) -ne 0 ]] || [[ -z ${SUDO_USER:-} ]]; then
    fail "Please run 'sudo $0'"
fi

# Check if running on WSL (Windows Subsystem for Linux)
if ! grep -qi Microsoft /proc/version && ! grep -qi WSL /proc/version; then
    fail "NOT running on WSL, aborting"
fi

# Detect WSL version
WSL_VERSION=$(grep -oP "WSL\K[0-9]" /proc/version || echo "1")
echo "Detected WSL${WSL_VERSION}"

# Set sudo timeout to 1 hour
if ! grep -q "timestamp_timeout=3600" /etc/sudoers; then
    echo 'Defaults        timestamp_timeout=3600' >> /etc/sudoers
fi

# Create necessary directories and set permissions
mkdir -p /root/.gnupg
chmod 700 /root/.gnupg/

# Create dir for repos and repos list for helper functions
sudo -u "$SUDO_USER" mkdir -p "/home/$SUDO_USER/git"
sudo -u "$SUDO_USER" touch "/home/$SUDO_USER/git/repos"

# Import GPG key for apt-fast
gpg --no-default-keyring --keyring gnupg-ring:/usr/share/keyrings/apt-fast-keyring.gpg \
    --keyserver keyserver.ubuntu.com --recv-keys 1EE2FF37CA8DA16B || true
chmod go+r /usr/share/keyrings/apt-fast-keyring.gpg

# Add apt-fast repository
CODENAME=$(lsb_release -cs)
echo "deb [signed-by=/usr/share/keyrings/apt-fast-keyring.gpg] http://ppa.launchpad.net/apt-fast/stable/ubuntu $CODENAME main" | \
    tee /etc/apt/sources.list.d/apt-fast.list > /dev/null

# Add GitHub CLI repository
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | \
    dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | \
    tee /etc/apt/sources.list.d/github-cli.list > /dev/null

# Update package lists
apt-get update

# Set non-interactive mode for apt
export DEBIAN_FRONTEND=noninteractive

# Install apt-fast
apt-get -qy install apt-fast
if [[ -f apt-fast.conf ]]; then
    cp apt-fast.conf /etc/
    chown root:root /etc/apt-fast.conf
fi

# Copy logrotate.conf to /etc/
if [[ -f logrotate.conf ]]; then
    cp logrotate.conf /etc/
fi

echo "Installing essential packages..."

# Core development tools
apt-fast -qy install \
    build-essential \
    ca-certificates \
    curl \
    wget \
    git \
    git-lfs \
    software-properties-common \
    apt-transport-https \
    gnupg \
    lsb-release

# Python ecosystem
apt-fast -qy install \
    python3 \
    python3-pip \
    python3-venv \
    python-is-python3 \
    pipx

# Modern CLI tools (available in Ubuntu repos)
apt-fast -qy install \
    bat \
    fd-find \
    ripgrep \
    fzf \
    jq \
    htop \
    btop \
    ncdu \
    tree \
    tmux \
    parallel \
    rsync \
    pigz \
    unzip \
    zip \
    p7zip-full

# Development essentials
apt-fast -qy install \
    gh \
    vim \
    neovim \
    exuberant-ctags \
    universal-ctags \
    silversearcher-ag \
    dos2unix \
    bash-completion

# System utilities
apt-fast -qy install \
    openssh-client \
    cron \
    unattended-upgrades \
    ubuntu-release-upgrader-core \
    lsyncd \
    tldr

# Libraries for data science and development
apt-fast -qy install \
    libglib2.0-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libssl-dev \
    libffi-dev \
    liblzma-dev \
    libncurses5-dev \
    libncursesw5-dev \
    xz-utils \
    tk-dev

# Perform a full system upgrade
echo "Performing system upgrade..."
env DEBIAN_FRONTEND=noninteractive APT_LISTCHANGES_FRONTEND=mail \
    apt-fast full-upgrade -qy \
    -o Dpkg::Options::='--force-confdef' \
    -o Dpkg::Options::='--force-confold'

# Cleanup
apt -qy autoremove
apt -qy autoclean

echo "Base setup complete!"
echo "Next steps:"
echo "  1. Run: source setup-dev-tools.sh (for modern CLI tools)"
echo "  2. Run: source setup-modern-python.sh (for uv, ruff, etc.)"
echo "  3. Run: source setup-conda.sh (for conda/mamba)"
echo "  4. Run: source install-r.sh (for R)"
echo "  5. Optionally: sudo ./setup-containers.sh (for Docker)"
echo "  6. Optionally: sudo ./setup-gpu.sh (for CUDA support)"

