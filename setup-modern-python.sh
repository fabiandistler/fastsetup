#!/usr/bin/env bash
# Modern Python Development Setup - 2025 Edition
# Installs uv, ruff, mypy, and other modern Python tools
set -Eeuo pipefail

echo "Setting up modern Python development environment..."

# Install uv (ultra-fast Python package installer and resolver)
echo "Installing uv..."
curl -LsSf https://astral.sh/uv/install.sh | sh

# Add uv to PATH for current session
export PATH="$HOME/.cargo/bin:$PATH"

# Install pipx packages if not already installed
echo "Ensuring pipx is configured..."
python3 -m pip install --user --upgrade pipx
python3 -m pipx ensurepath

# Install modern Python tools via pipx
echo "Installing modern Python development tools..."

# Ruff - extremely fast Python linter and formatter (replaces black, flake8, isort, etc.)
pipx install ruff

# uv can also be installed via pipx if cargo isn't available
pipx install uv || true

# Mypy - static type checker
pipx install mypy

# Poetry - dependency management (alternative to pip-tools)
pipx install poetry

# Hatch - modern Python project manager
pipx install hatch

# Rye - comprehensive Python project manager (alternative to Poetry)
pipx install rye

# Pyright - static type checker (Microsoft)
npm install -g pyright 2>/dev/null || echo "Skipping pyright (npm not found)"

# Additional useful tools
pipx install ipython          # Enhanced Python REPL
pipx install jupyterlab       # Jupyter notebooks
pipx install rich-cli         # Pretty terminal output
pipx install httpie           # HTTP client
pipx install pre-commit       # Git hook framework
pipx install cookiecutter     # Project templates
pipx install copier           # Modern project scaffolding
pipx install bpython          # Fancy Python REPL
pipx install ptpython         # Another great Python REPL

# Data science specific tools
echo "Installing data science tools..."
pipx install datasette        # Explore data with SQL
pipx install visidata         # Terminal spreadsheet viewer
pipx install dvc              # Data version control

# Configure uv
echo "Configuring uv..."
mkdir -p ~/.config/uv
cat > ~/.config/uv/uv.toml <<EOF
# uv configuration - 2025 best practices
[pip]
# Use the system Python by default
system-site-packages = false

# Compile Python files for faster imports
compile-bytecode = true

# Use faster resolution algorithm
resolution = "highest"

[cache]
# Cache directory (default: ~/.cache/uv)
# dir = "~/.cache/uv"
EOF

# Configure ruff
echo "Configuring ruff..."
cat > ~/.ruff.toml <<EOF
# Ruff configuration - 2025 best practices
# Ultra-fast Python linter and formatter

# Extend the default ruff config
target-version = "py311"
line-length = 100

[lint]
# Enable modern linting rules
select = [
    "E",    # pycodestyle errors
    "W",    # pycodestyle warnings
    "F",    # pyflakes
    "I",    # isort
    "B",    # flake8-bugbear
    "C4",   # flake8-comprehensions
    "UP",   # pyupgrade
    "ARG",  # flake8-unused-arguments
    "SIM",  # flake8-simplify
    "PL",   # pylint
    "RUF",  # ruff-specific rules
]

# Ignore specific rules
ignore = [
    "E501",  # line too long (handled by formatter)
    "B008",  # do not perform function calls in argument defaults
    "PLR0913",  # too many arguments
]

# Allow autofix for all enabled rules
fixable = ["ALL"]
unfixable = []

[format]
# Use double quotes for strings
quote-style = "double"

# Indent with spaces
indent-style = "space"

# Unix line endings
line-ending = "lf"
EOF

# Add useful aliases to bashrc if not present
BASHRC_ADDITIONS="
# Modern Python tools aliases - Added by fastsetup
alias py='python3'
alias ipy='ipython'
alias jlab='jupyter lab'
alias jnb='jupyter notebook'

# uv aliases (faster pip)
alias pip='uv pip'
alias pipinstall='uv pip install'
alias pipreq='uv pip compile'

# Ruff shortcuts
alias lint='ruff check .'
alias format='ruff format .'
alias lintfix='ruff check --fix .'
"

if ! grep -q "Modern Python tools aliases" ~/.bashrc 2>/dev/null; then
    echo "$BASHRC_ADDITIONS" >> ~/.bashrc
fi

# Create a modern Python project template
echo "Creating project template..."
mkdir -p ~/templates
cat > ~/templates/pyproject.toml.template <<'EOF'
[project]
name = "your-project-name"
version = "0.1.0"
description = "A modern Python project"
authors = [{name = "Your Name", email = "your.email@example.com"}]
readme = "README.md"
requires-python = ">=3.11"
dependencies = []

[project.optional-dependencies]
dev = [
    "ruff>=0.1.0",
    "mypy>=1.0.0",
    "pytest>=7.0.0",
    "pytest-cov>=4.0.0",
    "pre-commit>=3.0.0",
]

[build-system]
requires = ["hatchling"]
build-backend = "hatchling.build"

[tool.ruff]
target-version = "py311"
line-length = 100

[tool.ruff.lint]
select = ["E", "W", "F", "I", "B", "C4", "UP", "ARG", "SIM", "PL", "RUF"]

[tool.mypy]
python_version = "3.11"
warn_return_any = true
warn_unused_configs = true
disallow_untyped_defs = true

[tool.pytest.ini_options]
testpaths = ["tests"]
python_files = ["test_*.py", "*_test.py"]
python_functions = ["test_*"]
EOF

cat > ~/templates/.pre-commit-config.yaml.template <<'EOF'
# Pre-commit hooks configuration - 2025 best practices
repos:
  - repo: https://github.com/astral-sh/ruff-pre-commit
    rev: v0.1.15
    hooks:
      - id: ruff
        args: [--fix]
      - id: ruff-format

  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.5.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files
      - id: check-merge-conflict
      - id: check-toml
      - id: debug-statements

  - repo: https://github.com/pre-commit/mirrors-mypy
    rev: v1.8.0
    hooks:
      - id: mypy
        additional_dependencies: [types-all]
EOF

echo ""
echo "Modern Python development environment setup complete!"
echo ""
echo "Installed tools:"
echo "  - uv: Ultra-fast package installer (pip replacement)"
echo "  - ruff: Lightning-fast linter & formatter (replaces black, flake8, isort)"
echo "  - mypy: Static type checker"
echo "  - poetry/hatch/rye: Modern project managers"
echo "  - ipython/jupyterlab: Interactive Python"
echo "  - pre-commit: Git hook framework"
echo "  - And many more data science tools!"
echo ""
echo "Quick start:"
echo "  uv venv              # Create a virtual environment"
echo "  source .venv/bin/activate"
echo "  uv pip install <package>  # Install packages"
echo "  ruff check .         # Lint your code"
echo "  ruff format .        # Format your code"
echo ""
echo "Project templates available in ~/templates/"
echo ""
echo "Please reload your shell or run: source ~/.bashrc"
