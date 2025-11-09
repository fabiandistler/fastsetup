# FastSetup - WSL Development Environment 2025

> Complete, modern WSL setup for data science and software development

A comprehensive, automated setup for Windows Subsystem for Linux (WSL) optimized for data science, machine learning, and modern software development workflows in 2025.

## Features

- **Modern Python Stack**: uv, ruff, mypy, and latest tools
- **Data Science Ready**: Conda/Micromamba, R with rig, Jupyter
- **Developer Tools**: Modern CLI tools (eza, zoxide, starship, ripgrep, etc.)
- **Container Support**: Docker and Podman integration
- **GPU Acceleration**: CUDA toolkit and deep learning frameworks
- **Optimized**: Fast package installation with apt-fast
- **Batteries Included**: Pre-configured with sensible defaults

## Quick Start

### Prerequisites

- Windows 10 21H2+ or Windows 11
- WSL2 enabled ([Installation Guide](https://learn.microsoft.com/en-us/windows/wsl/install))
- Ubuntu 22.04 or 24.04 on WSL

### One-Line Installation

```bash
# Clone and start setup
sudo apt update && sudo apt -y install git
git clone https://github.com/fabiandistler/fastsetup.git
cd fastsetup
```

## Installation Steps

### 1. Base System Setup

Install essential packages, modern CLI tools, and configure system:

```bash
# Run base setup (requires sudo)
sudo ./ubuntu-wsl.sh

# Enable automatic security updates
sudo dpkg-reconfigure --priority=low unattended-upgrades
```

This installs:
- Build tools and development essentials
- Modern CLI tools (ripgrep, fd, bat, fzf, jq, btop, etc.)
- Git, GitHub CLI, Neovim
- Python 3.11+ with pip and pipx
- System libraries for data science

### 2. Modern Development Tools

Install enhanced CLI tools for better productivity:

```bash
source setup-dev-tools.sh
```

**Installs:**
- **eza**: Modern `ls` replacement with icons
- **zoxide**: Smart `cd` that learns your habits
- **starship**: Beautiful, fast shell prompt
- **atuin**: Magical shell history search
- **delta**: Better `git diff` with syntax highlighting
- **lazygit**: Terminal UI for git
- **bottom/btop**: Modern system monitor
- **dust**: Better `du` for disk usage
- **procs**: Modern `ps` replacement
- **mise**: Universal version manager
- **direnv**: Directory-based environment management
- And many more!

### 3. Python Development

Choose your Python package management strategy:

#### Option A: Modern Python (uv + ruff) - Recommended

```bash
source setup-modern-python.sh
```

**Installs:**
- **uv**: Ultra-fast pip replacement (10-100x faster)
- **ruff**: Lightning-fast linter & formatter (replaces black, flake8, isort)
- **mypy**: Static type checker
- **poetry/hatch/rye**: Modern project managers
- **ipython/jupyterlab**: Interactive environments
- **pre-commit**: Git hooks for code quality

**Quick usage:**
```bash
# Create virtual environment
uv venv
source .venv/bin/activate

# Install packages (super fast!)
uv pip install pandas numpy scikit-learn

# Lint and format
ruff check .
ruff format .
```

#### Option B: Conda/Mamba (for data science)

```bash
source setup-conda.sh
```

Choose from:
1. **Miniforge3** (conda + mamba) - Full featured
2. **Micromamba** - Lightweight and fast
3. **Both** - Maximum flexibility

**Quick usage:**
```bash
# Create environment
mamba create -n myenv python=3.11
conda activate myenv

# Use template for data science
mamba env create -f ~/environment-template.yml
```

#### Best Practice: Use Both

For the best experience, use **uv for general Python development** and **conda for data science projects** with complex dependencies.

### 4. R Development

Install R with modern tools:

```bash
source install-r.sh
```

**Installs:**
- **R** (latest version via rig)
- **radian**: Modern R console with syntax highlighting
- **tidyverse, data.table, arrow**: Core data science packages
- **devtools, usethis, testthat**: Development tools
- **pak**: Fast package manager
- **renv**: Project-specific package management
- **targets**: Modern pipeline toolkit

**Quick usage:**
```bash
# Start enhanced R console
r  # Uses radian

# Create new R project
~/create-r-project.sh my-analysis
```

### 5. Containers (Optional)

```bash
sudo ./setup-containers.sh
```

Choose from:
1. **Docker Desktop** (recommended for WSL)
2. **Docker Engine** (native Linux)
3. **Podman** (daemonless alternative)
4. **Both** Docker and Podman

**Quick usage:**
```bash
# Docker
docker run hello-world
docker compose up

# Podman (rootless)
podman run hello-world
podman-compose up
```

### 6. GPU/CUDA (Optional)

For machine learning with NVIDIA GPUs:

```bash
sudo ./setup-gpu.sh
```

**Installs:**
- CUDA Toolkit (12.6, 12.0, or 11.8)
- cuDNN (deep learning library)
- NCCL (multi-GPU communication)
- TensorRT (inference optimization)
- PyTorch/TensorFlow/JAX with GPU support

**Test GPU:**
```bash
nvidia-smi
python3 ~/test-gpu.py
```

### 7. Dotfiles (Optional)

Set up your personal configuration:

```bash
source dotfiles.sh
```

This will clone your dotfiles repository and configure git.

### 8. Bash-it (Optional)

Enhanced bash experience:

```bash
git clone --depth=1 https://github.com/Bash-it/bash-it.git ~/.bash_it
~/.bash_it/install.sh

# Enable useful completions
bash-it enable completion conda defaults docker git github-cli pip tmux

# Enable plugins
bash-it enable plugin fzf direnv docker pyenv python tmux
```

## Tool Overview

### Modern CLI Tools

| Old Tool | New Tool | Description |
|----------|----------|-------------|
| `ls` | `eza` | List files with icons and colors |
| `cd` | `zoxide` (z) | Smart directory jumping |
| `cat` | `bat` | Syntax highlighting for files |
| `find` | `fd` | User-friendly file search |
| `grep` | `ripgrep` (rg) | Fast recursive search |
| `du` | `dust` | Intuitive disk usage |
| `ps` | `procs` | Modern process viewer |
| `top` | `btop` | Beautiful system monitor |
| `sed` | `sd` | Simpler find & replace |
| prompt | `starship` | Fast, customizable prompt |

### Python Tools

| Tool | Purpose | Why |
|------|---------|-----|
| **uv** | Package installer | 10-100x faster than pip |
| **ruff** | Linter & formatter | Replaces black, flake8, isort; 10-100x faster |
| **mypy** | Type checking | Catch errors before runtime |
| **poetry** | Dependency management | Reproducible builds |
| **pre-commit** | Git hooks | Automatic code quality checks |
| **ipython** | REPL | Better interactive Python |

### Data Science Stack

#### Python
- **pandas/polars**: DataFrames (polars is faster)
- **numpy/scipy**: Numerical computing
- **scikit-learn**: Machine learning
- **pytorch/tensorflow/jax**: Deep learning
- **jupyterlab**: Interactive notebooks
- **duckdb**: Fast analytics
- **arrow**: Efficient data I/O

#### R
- **tidyverse**: Data manipulation & visualization
- **data.table**: Fast data manipulation
- **arrow**: Interop with Python
- **targets**: Pipeline management
- **renv**: Reproducible environments

## Useful Aliases

All installed automatically:

### Modern CLI
```bash
ls → eza --icons
ll → eza -la --icons
cat → bat
cd → z (zoxide)
```

### Git
```bash
gs → git status
ga → git add
gc → git commit
gp → git push
gl → git pull
gd → git diff
git-ui → lazygit
```

### Python
```bash
py → python3
ipy → ipython
jlab → jupyter lab
pip → uv pip (if uv installed)
lint → ruff check .
format → ruff format .
```

### R
```bash
r → radian (enhanced R console)
```

### Docker/Podman
```bash
dps → docker ps
dc → docker compose
dcup → docker compose up -d
```

### Conda
```bash
ca → conda activate
cda → conda deactivate
mm → micromamba
```

## Project Templates

### Python Project

```bash
# Use the template
cp ~/templates/pyproject.toml.template pyproject.toml
cp ~/templates/.pre-commit-config.yaml.template .pre-commit-config.yaml

# Create environment
uv venv
source .venv/bin/activate
uv pip install -e ".[dev]"

# Set up pre-commit
pre-commit install
```

### R Project

```bash
# Use the helper script
~/create-r-project.sh my-analysis
cd my-analysis
r  # Start R
```

### Docker Project

```bash
cp ~/docker-compose-template.yml docker-compose.yml
cp ~/.env-template .env
# Edit files as needed
docker compose up -d
```

## Best Practices

### Python Development

1. **Use virtual environments** for every project
   ```bash
   uv venv
   source .venv/bin/activate
   ```

2. **Use ruff** for linting and formatting
   ```bash
   ruff check --fix .
   ruff format .
   ```

3. **Use type hints** and mypy
   ```python
   def greet(name: str) -> str:
       return f"Hello, {name}!"
   ```

4. **Use pre-commit hooks**
   ```bash
   pre-commit install
   ```

### Data Science

1. **Use conda for complex dependencies** (numpy, scipy, PyTorch)
2. **Use uv for pure Python packages** (faster)
3. **Pin versions** in environment files
4. **Use DVC** for data version control
5. **Use targets/makefiles** for reproducible pipelines

### R Development

1. **Use renv** for project-specific packages
2. **Use targets** for pipeline management
3. **Use radian** as your R console
4. **Use pak** for fast package installation

### Git Workflow

1. **Use lazygit** for interactive git operations
2. **Use delta** for better diffs
3. **Use pre-commit** for automated checks
4. **Write good commit messages**

### Container Best Practices

1. **Use Docker Compose** for multi-container apps
2. **Use .dockerignore** to exclude files
3. **Use multi-stage builds** to reduce image size
4. **Pin base image versions**
5. **Don't run as root** in containers

## Performance Tips

### Faster Package Installation

- **Python**: Use `uv pip` instead of `pip` (10-100x faster)
- **Conda**: Use `mamba` instead of `conda` (5-10x faster)
- **System**: Already using `apt-fast` for parallel downloads

### Faster Code

- **Python**: Use `ruff` instead of black/flake8 (10-100x faster)
- **Search**: Use `ripgrep` instead of grep (2-10x faster)
- **Find**: Use `fd` instead of find (3-5x faster)

### Memory Management

For GPU work:
```bash
export PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:512
export TF_FORCE_GPU_ALLOW_GROWTH=true
```

## Troubleshooting

### WSL Issues

**WSL won't start:**
```powershell
# In PowerShell (Admin)
wsl --shutdown
wsl --update
```

**Slow file access:**
- Keep project files in WSL filesystem (`/home/user/`), not Windows (`/mnt/c/`)

### Docker Issues

**Permission denied:**
```bash
# Log out and back in after installing Docker
# Or run:
newgrp docker
```

### GPU Issues

**CUDA not found:**
```bash
# Check Windows NVIDIA driver
# In PowerShell:
nvidia-smi

# Restart WSL
wsl --shutdown
```

**PyTorch not using GPU:**
```python
import torch
print(torch.cuda.is_available())  # Should be True
```

## VSCode Integration

### Recommended Extensions

- **Python**: ms-python.python
- **Pylance**: ms-python.vscode-pylance
- **Jupyter**: ms-toolsai.jupyter
- **R**: reditorsupport.r
- **Docker**: ms-azuretools.vscode-docker
- **Remote - WSL**: ms-vscode-remote.remote-wsl
- **GitLens**: eamodio.gitlens

### Connect to WSL

1. Install "Remote - WSL" extension
2. Click green icon in bottom-left corner
3. Select "New WSL Window"

## Maintenance

### Update System

```bash
sudo apt update && sudo apt upgrade -y
```

### Update Python Tools

```bash
pipx upgrade-all
uv self update
```

### Update Conda

```bash
mamba update -n base mamba conda
```

### Update R Packages

```r
pak::pak_update()
```

### Cleanup

```bash
# System
sudo apt autoremove -y
sudo apt clean

# Docker
docker system prune -af

# Conda
conda clean -a

# Python cache
find . -type d -name __pycache__ -exec rm -rf {} +
```

## Additional Resources

### Documentation

- [WSL Documentation](https://learn.microsoft.com/en-us/windows/wsl/)
- [Python uv](https://github.com/astral-sh/uv)
- [Ruff](https://docs.astral.sh/ruff/)
- [Modern Unix](https://github.com/ibraheemdev/modern-unix)

### Learning Resources

- [Python Best Practices](https://docs.python-guide.org/)
- [R for Data Science](https://r4ds.hadley.nz/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

## What's New in 2025

- **uv**: Revolutionary Python package installer
- **ruff**: All-in-one linter and formatter
- **mise**: Universal version manager
- **starship**: Cross-shell prompt
- **zoxide**: Smart directory jumping
- **Micromamba**: Ultra-lightweight conda
- **Polars**: Lightning-fast DataFrame library
- **DuckDB**: In-process analytical database

## Contributing

Contributions welcome! Please:

1. Fork the repository
2. Create a feature branch
3. Submit a pull request

## License

MIT License - See [LICENSE](LICENSE) file

## Credits

Created and maintained for modern development workflows.

---

**Questions or Issues?** Open an issue on GitHub!

**Pro Tip:** After installation, restart your terminal and enjoy your supercharged development environment!
