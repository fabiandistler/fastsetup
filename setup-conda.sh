#!/usr/bin/env bash
# Conda/Mamba Setup - 2025 Edition
# Provides options for Miniforge (conda) or Micromamba
set -Eeuo pipefail

echo "Modern Python package management setup for data science"
echo ""
echo "Choose your preferred option:"
echo "  1) Miniforge3 (conda + mamba) - Full featured, ~500MB"
echo "  2) Micromamba - Lightweight, fast, ~15MB"
echo "  3) Both (recommended for maximum flexibility)"
echo ""
read -p "Enter choice [1-3] (default: 3): " CHOICE
CHOICE=${CHOICE:-3}

# Detect OS and architecture
case "$OSTYPE" in
  darwin*)
    case $(uname -m) in
      arm64)
        MINIFORGE_URL=https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-MacOSX-arm64.sh
        MICROMAMBA_URL=https://micro.mamba.pm/api/micromamba/osx-arm64/latest
        ;;
      *)
        MINIFORGE_URL=https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-MacOSX-x86_64.sh
        MICROMAMBA_URL=https://micro.mamba.pm/api/micromamba/osx-64/latest
        ;;
    esac ;;
  linux*)
    case $(uname -m) in
      aarch64)
        MINIFORGE_URL=https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-aarch64.sh
        MICROMAMBA_URL=https://micro.mamba.pm/api/micromamba/linux-aarch64/latest
        ;;
      *)
        MINIFORGE_URL=https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh
        MICROMAMBA_URL=https://micro.mamba.pm/api/micromamba/linux-64/latest
        ;;
    esac ;;
  *)
    echo "Unknown OS: $OSTYPE"
    exit 1
    ;;
esac

# Detect shell
case "$SHELL" in
  *bin/zsh*)   SHELL_NAME=zsh ;;
  *bin/bash*)  SHELL_NAME=bash ;;
  *bin/fish*)  SHELL_NAME=fish ;;
  *)           SHELL_NAME=bash ;;
esac

# Install Miniforge
if [[ "$CHOICE" == "1" ]] || [[ "$CHOICE" == "3" ]]; then
    echo ""
    echo "Installing Miniforge3 (conda + mamba)..."
    wget -q --show-progress "$MINIFORGE_URL" -O Miniforge3.sh
    bash Miniforge3.sh -b -p "$HOME/miniforge3"
    rm Miniforge3.sh

    # Initialize conda
    "$HOME/miniforge3/bin/conda" init "$SHELL_NAME"

    # Configure conda
    "$HOME/miniforge3/bin/conda" config --set auto_activate_base false
    "$HOME/miniforge3/bin/conda" config --set channel_priority strict

    # Install mamba (usually comes with miniforge, but ensure it's latest)
    "$HOME/miniforge3/bin/conda" install -y -q mamba

    echo "Miniforge3 installed successfully!"
fi

# Install Micromamba
if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "3" ]]; then
    echo ""
    echo "Installing Micromamba..."

    # Install micromamba
    cd "$HOME"
    mkdir -p ~/.local/bin
    curl -Ls "$MICROMAMBA_URL" | tar -xvj -C ~/.local/bin --strip-components=1 bin/micromamba

    # Initialize micromamba
    ~/.local/bin/micromamba shell init -s "$SHELL_NAME" -p ~/micromamba

    echo "Micromamba installed successfully!"
fi

# Create conda configuration
mkdir -p ~/.conda
cat > ~/.condarc <<'EOF'
# Conda configuration - 2025 best practices
channels:
  - conda-forge
  - defaults

channel_priority: strict

# Don't auto-activate base environment
auto_activate_base: false

# Show channel URLs when installing
show_channel_urls: true

# Always use pip for pip packages
pip_interop_enabled: true

# Disable anaconda reporting
report_errors: false

# Environment variables
env_prompt: '({name}) '
EOF

# Create useful conda/mamba aliases
CONDA_ALIASES="
# Conda/Mamba aliases - Added by fastsetup
alias conda-create='mamba create'
alias conda-install='mamba install'
alias conda-update='mamba update'
alias conda-search='mamba search'
alias ca='conda activate'
alias cda='conda deactivate'
alias cenv='conda env list'
alias cinfo='conda info'

# Micromamba aliases (if installed)
if command -v micromamba &> /dev/null; then
    alias mm='micromamba'
    alias mma='micromamba activate'
    alias mmd='micromamba deactivate'
    alias mmi='micromamba install'
    alias mmc='micromamba create'
fi
"

if ! grep -q "Conda/Mamba aliases - Added by fastsetup" ~/.bashrc 2>/dev/null; then
    echo "$CONDA_ALIASES" >> ~/.bashrc
fi

# Create a template environment file
cat > ~/environment-template.yml <<'EOF'
# Conda environment template - 2025 data science stack
name: ds-env
channels:
  - conda-forge
  - defaults

dependencies:
  # Python
  - python=3.11

  # Core data science
  - numpy
  - pandas
  - polars  # Modern, faster alternative to pandas
  - scipy
  - scikit-learn

  # Visualization
  - matplotlib
  - seaborn
  - plotly
  - altair

  # Jupyter
  - jupyterlab
  - ipywidgets
  - nbconvert

  # Deep learning (choose one or more)
  # - pytorch
  # - tensorflow
  # - jax

  # Development tools
  - ipython
  - black
  - ruff
  - mypy
  - pytest

  # Database & I/O
  - sqlalchemy
  - pyarrow
  - fastparquet

  # Utilities
  - tqdm
  - requests
  - python-dotenv

  # Pip packages (if not available via conda)
  - pip
  - pip:
    - uv
    - rich
EOF

echo ""
echo "=========================================="
echo "Conda/Mamba setup complete!"
echo "=========================================="
echo ""

if [[ "$CHOICE" == "1" ]] || [[ "$CHOICE" == "3" ]]; then
    echo "Miniforge3 installed at: ~/miniforge3"
    echo "  Use: conda or mamba commands"
fi

if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "3" ]]; then
    echo "Micromamba installed at: ~/.local/bin/micromamba"
    echo "  Use: micromamba command (alias: mm)"
fi

echo ""
echo "Quick start:"
echo "  1. Reload shell: source ~/.bashrc"
if [[ "$CHOICE" == "1" ]] || [[ "$CHOICE" == "3" ]]; then
    echo "  2. Create environment: mamba create -n myenv python=3.11"
    echo "  3. Activate: conda activate myenv"
fi
if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "3" ]]; then
    echo "  2. Create environment: micromamba create -n myenv python=3.11"
    echo "  3. Activate: micromamba activate myenv"
fi
echo ""
echo "Template environment file created: ~/environment-template.yml"
echo "  Use: mamba env create -f ~/environment-template.yml"
echo ""
echo "Configuration saved to: ~/.condarc"
echo ""
echo "IMPORTANT: Please close and reopen your terminal!"
echo ""

