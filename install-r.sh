#!/usr/bin/env bash
# R Setup - 2025 Edition
# Installs R via rig, system dependencies, and modern R tools
set -Eeuo pipefail

echo "Setting up R for data science and development..."

# Install rig (R Installation Manager)
echo "Installing rig (R Installation Manager)..."
sudo curl -L https://rig.r-pkg.org/deb/rig.gpg -o /etc/apt/trusted.gpg.d/rig.gpg
sudo sh -c 'echo "deb http://rig.r-pkg.org/deb rig main" > /etc/apt/sources.list.d/rig.list'

sudo apt-fast update
sudo apt-fast install -yq r-rig

# Install latest R version
echo "Installing latest R version..."
rig add release

# Set default R version
rig default release

# Install common R system dependencies
echo "Installing R system dependencies..."
sudo apt-fast install -yq \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libudunits2-dev \
    libgdal-dev \
    libproj-dev \
    libgeos-dev \
    libfontconfig1-dev \
    libcairo2-dev \
    libgit2-dev \
    libfribidi-dev \
    libharfbuzz-dev \
    libfreetype6-dev \
    libpng-dev \
    libtiff5-dev \
    libjpeg-dev \
    libhdf5-dev \
    libnetcdf-dev \
    pandoc \
    pandoc-citeproc \
    texlive-latex-base \
    texlive-latex-extra \
    texlive-fonts-recommended \
    cmake

# Install radian (modern R REPL with syntax highlighting and auto-completion)
echo "Installing radian (modern R console)..."
pipx install radian

# Install R package manager tools
echo "Installing R package managers..."
pipx install radian
# Note: pak and renv are installed via R below

# Create R configuration directory
mkdir -p ~/.config/R

# Create .Rprofile with modern setup
cat > ~/.Rprofile <<'EOF'
# R Profile - 2025 Edition
# Modern R setup for data science

# Set CRAN mirror
options(repos = c(CRAN = "https://cloud.r-project.org/"))

# Enable parallel installation
options(Ncpus = parallel::detectCores())

# Improved error handling
options(error = rlang::entrace)

# Use pak for package installation (install if not available)
if (!requireNamespace("pak", quietly = TRUE)) {
  install.packages("pak")
}

# Load frequently used packages silently
suppressMessages({
  if (interactive()) {
    # Check and install common packages
    required_packages <- c("tidyverse", "data.table", "devtools", "usethis", "here")
    missing_packages <- required_packages[!sapply(required_packages, requireNamespace, quietly = TRUE)]

    if (length(missing_packages) > 0) {
      message("Installing missing packages: ", paste(missing_packages, collapse = ", "))
      pak::pkg_install(missing_packages)
    }
  }
})

# Custom startup message
if (interactive()) {
  cat("\n")
  cat("R version:", R.version.string, "\n")
  cat("Tip: Use 'pak::pkg_install()' for fast package installation\n")
  cat("Tip: Use 'radian' for enhanced R console (run in terminal)\n")
  cat("\n")
}

# Set width for better display
options(width = 120)

# Better print for data frames
options(max.print = 100)

# Customize ggplot2 theme if available
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ggplot2::theme_set(ggplot2::theme_minimal())
}
EOF

# Install essential R packages
echo "Installing essential R packages..."
R --quiet --no-save <<'RSCRIPT'
# Install pak first (modern package manager)
if (!requireNamespace("pak", quietly = TRUE)) {
  install.packages("pak", repos = "https://r-lib.github.io/p/pak/stable/")
}

library(pak)

# Core tidyverse and data manipulation
pkg_install(c(
  "tidyverse",      # Collection of data science packages
  "data.table",     # Fast data manipulation
  "dtplyr",         # data.table backend for dplyr
  "arrow",          # Apache Arrow for fast data I/O
  "duckdb",         # In-process SQL database
  "dbplyr"          # Database backend for dplyr
))

# Development tools
pkg_install(c(
  "devtools",       # Package development
  "usethis",        # Project setup automation
  "roxygen2",       # Documentation
  "testthat",       # Testing
  "pkgdown",        # Package websites
  "rcmdcheck",      # R CMD check
  "remotes"         # Install from remote sources
))

# Modern R tools
pkg_install(c(
  "renv",           # Project-specific package management
  "targets",        # Pipeline toolkit
  "here",           # Path management
  "fs",             # File system operations
  "glue",           # String interpolation
  "cli",            # Command line interfaces
  "rlang"           # Low-level R programming
))

# Visualization
pkg_install(c(
  "ggplot2",        # Grammar of graphics (part of tidyverse)
  "patchwork",      # Combine plots
  "gganimate",      # Animated plots
  "plotly",         # Interactive plots
  "gt",             # Beautiful tables
  "scales"          # Scale functions for ggplot2
))

# Statistics and modeling
pkg_install(c(
  "broom",          # Tidy model outputs
  "modelr",         # Modeling functions
  "infer",          # Tidy statistical inference
  "tidymodels"      # Modeling ecosystem
))

# R Markdown and communication
pkg_install(c(
  "rmarkdown",      # Dynamic documents
  "knitr",          # Report generation
  "quarto"          # Next-gen publishing
))

cat("\nEssential R packages installed successfully!\n")
RSCRIPT

# Create R aliases
R_ALIASES="
# R aliases - Added by fastsetup
alias R='R --no-save --no-restore'
alias r='radian'  # Use radian as default R console
alias rstudio='echo \"Start RStudio from Windows: wsl.exe radian\"'
"

if ! grep -q "R aliases - Added by fastsetup" ~/.bashrc 2>/dev/null; then
    echo "$R_ALIASES" >> ~/.bashrc
fi

# Create a template R project structure script
cat > ~/create-r-project.sh <<'EOF'
#!/usr/bin/env bash
# Create a modern R project structure

if [ -z "$1" ]; then
    echo "Usage: $0 <project-name>"
    exit 1
fi

PROJECT=$1

mkdir -p "$PROJECT"/{R,data,docs,tests,output}
cd "$PROJECT"

# Create basic files
cat > README.md <<RDME
# $PROJECT

## Overview
Brief project description

## Setup
\`\`\`r
renv::restore()
\`\`\`

## Structure
- \`R/\` - R scripts and functions
- \`data/\` - Raw data
- \`docs/\` - Documentation
- \`tests/\` - Unit tests
- \`output/\` - Results and figures
RDME

cat > .gitignore <<GI
.Rproj.user
.Rhistory
.RData
.Ruserdata
*.Rproj
renv/library/
renv/staging/
GI

cat > _targets.R <<'TARGETS'
# Targets pipeline
library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("tidyverse")
)

list(
  tar_target(data_file, "data/input.csv", format = "file"),
  tar_target(data, read_csv(data_file))
)
TARGETS

# Initialize renv
R --quiet --no-save -e "renv::init()"

echo "R project '$PROJECT' created successfully!"
echo "Next steps:"
echo "  cd $PROJECT"
echo "  r  # Start R with radian"
EOF

chmod +x ~/create-r-project.sh

sudo apt -qy autoremove

echo ""
echo "=========================================="
echo "R setup complete!"
echo "=========================================="
echo ""
echo "Installed:"
echo "  - R (via rig) - Latest release version"
echo "  - radian - Modern R console with syntax highlighting"
echo "  - Essential R packages (tidyverse, data.table, etc.)"
echo "  - System dependencies for most R packages"
echo ""
echo "Quick start:"
echo "  r                  # Start radian (enhanced R console)"
echo "  R                  # Start standard R console"
echo "  rig list           # List installed R versions"
echo "  ~/create-r-project.sh myproject  # Create new R project"
echo ""
echo "Package management:"
echo "  pak::pkg_install('package')  # Fast package installation"
echo "  renv::init()                 # Initialize project-local package management"
echo ""
echo "Next: Install RStudio or use VSCode with R extension"
echo ""
