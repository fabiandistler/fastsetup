#!/usr/bin/env bash
# Container Setup - 2025 Edition
# Installs Docker and optionally Podman for containerization
set -Eeuo pipefail

# Check if running as root
if [[ $(id -u) -ne 0 ]] || [[ -z ${SUDO_USER:-} ]]; then
    echo "Please run with sudo: sudo $0"
    exit 1
fi

echo "Container Platform Setup for WSL"
echo ""
echo "Choose your preferred option:"
echo "  1) Docker Desktop (recommended for WSL - requires Windows Docker Desktop)"
echo "  2) Docker Engine (native Linux installation)"
echo "  3) Podman (daemonless alternative to Docker)"
echo "  4) Both Docker Engine and Podman"
echo ""
read -p "Enter choice [1-4] (default: 1): " CHOICE
CHOICE=${CHOICE:-1}

# Docker Desktop integration (WSL backend)
if [[ "$CHOICE" == "1" ]]; then
    echo ""
    echo "Docker Desktop WSL Integration"
    echo "=============================="
    echo ""
    echo "For WSL, we recommend using Docker Desktop for Windows with WSL2 backend."
    echo ""
    echo "Steps:"
    echo "  1. Install Docker Desktop for Windows from: https://www.docker.com/products/docker-desktop"
    echo "  2. In Docker Desktop settings, enable WSL2 integration"
    echo "  3. Select your WSL distributions to integrate with"
    echo ""
    echo "After installation, Docker will be available in WSL automatically."
    echo ""
    echo "Verify with: docker --version"
    echo ""
    exit 0
fi

# Docker Engine native installation
if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "4" ]]; then
    echo ""
    echo "Installing Docker Engine..."

    # Remove old versions
    apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true

    # Install prerequisites
    apt-fast install -yq \
        ca-certificates \
        curl \
        gnupg \
        lsb-release

    # Add Docker's official GPG key
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | \
        gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    # Set up the repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    apt-get update
    apt-fast install -yq \
        docker-ce \
        docker-ce-cli \
        containerd.io \
        docker-buildx-plugin \
        docker-compose-plugin

    # Create docker group and add user
    groupadd -f docker
    usermod -aG docker "$SUDO_USER"

    # Configure Docker daemon for WSL
    mkdir -p /etc/docker
    cat > /etc/docker/daemon.json <<'EOF'
{
  "features": {
    "buildkit": true
  },
  "experimental": false,
  "metrics-addr": "127.0.0.1:9323",
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
EOF

    # Start Docker service
    service docker start || true

    echo "Docker Engine installed successfully!"
fi

# Podman installation
if [[ "$CHOICE" == "3" ]] || [[ "$CHOICE" == "4" ]]; then
    echo ""
    echo "Installing Podman..."

    # Install Podman
    apt-fast install -yq \
        podman \
        podman-compose \
        buildah \
        skopeo

    # Configure Podman for rootless mode
    echo "Configuring Podman for rootless mode..."

    # Set up subuid and subgid for user
    if ! grep -q "^${SUDO_USER}:" /etc/subuid; then
        echo "${SUDO_USER}:100000:65536" >> /etc/subuid
    fi
    if ! grep -q "^${SUDO_USER}:" /etc/subgid; then
        echo "${SUDO_USER}:100000:65536" >> /etc/subgid
    fi

    # Create Podman config directory
    sudo -u "$SUDO_USER" mkdir -p "/home/$SUDO_USER/.config/containers"

    # Configure Podman registries
    cat > /etc/containers/registries.conf <<'EOF'
# Registries configuration for Podman
[registries.search]
registries = ['docker.io', 'quay.io', 'ghcr.io']

[registries.insecure]
registries = []

[registries.block]
registries = []
EOF

    # Configure storage
    sudo -u "$SUDO_USER" cat > "/home/$SUDO_USER/.config/containers/storage.conf" <<'EOF'
[storage]
driver = "overlay"
runroot = "/run/user/1000/containers"
graphroot = "/home/$USER/.local/share/containers/storage"

[storage.options]
mount_program = "/usr/bin/fuse-overlayfs"
EOF

    echo "Podman installed successfully!"
fi

# Create Docker/Podman aliases and helper scripts
CONTAINER_ALIASES="
# Container aliases - Added by fastsetup
"

if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "4" ]]; then
    CONTAINER_ALIASES+="
# Docker aliases
alias dps='docker ps'
alias dpsa='docker ps -a'
alias di='docker images'
alias dex='docker exec -it'
alias dlog='docker logs -f'
alias dclean='docker system prune -af'
alias dc='docker compose'
alias dcup='docker compose up -d'
alias dcdown='docker compose down'
alias dclogs='docker compose logs -f'
"
fi

if [[ "$CHOICE" == "3" ]] || [[ "$CHOICE" == "4" ]]; then
    CONTAINER_ALIASES+="
# Podman aliases
alias pps='podman ps'
alias ppsa='podman ps -a'
alias pi='podman images'
alias pex='podman exec -it'
alias plog='podman logs -f'
alias pclean='podman system prune -af'
alias pc='podman-compose'
alias pcup='podman-compose up -d'
alias pcdown='podman-compose down'

# Docker compatibility aliases for Podman
if ! command -v docker &> /dev/null; then
    alias docker='podman'
    alias docker-compose='podman-compose'
fi
"
fi

if ! grep -q "Container aliases - Added by fastsetup" /home/$SUDO_USER/.bashrc 2>/dev/null; then
    sudo -u "$SUDO_USER" bash -c "echo '$CONTAINER_ALIASES' >> /home/$SUDO_USER/.bashrc"
fi

# Create sample docker-compose.yml template
sudo -u "$SUDO_USER" cat > "/home/$SUDO_USER/docker-compose-template.yml" <<'EOF'
# Docker Compose template - 2025 best practices
version: '3.8'

services:
  # Example web application
  web:
    image: nginx:alpine
    container_name: web
    ports:
      - "8080:80"
    volumes:
      - ./web:/usr/share/nginx/html:ro
    restart: unless-stopped
    networks:
      - app-network
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Example database
  db:
    image: postgres:15-alpine
    container_name: db
    environment:
      POSTGRES_USER: ${POSTGRES_USER:-user}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:-password}
      POSTGRES_DB: ${POSTGRES_DB:-mydb}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    restart: unless-stopped
    networks:
      - app-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER:-user}"]
      interval: 30s
      timeout: 10s
      retries: 3

  # Example Redis cache
  redis:
    image: redis:7-alpine
    container_name: redis
    restart: unless-stopped
    networks:
      - app-network
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 30s
      timeout: 10s
      retries: 3

networks:
  app-network:
    driver: bridge

volumes:
  postgres_data:
EOF

# Create .env template
sudo -u "$SUDO_USER" cat > "/home/$SUDO_USER/.env-template" <<'EOF'
# Environment variables for Docker Compose
POSTGRES_USER=myuser
POSTGRES_PASSWORD=mypassword
POSTGRES_DB=mydb

# Application settings
APP_ENV=development
APP_DEBUG=true
EOF

# Create useful container management scripts
sudo -u "$SUDO_USER" cat > "/home/$SUDO_USER/docker-cleanup.sh" <<'EOF'
#!/usr/bin/env bash
# Docker cleanup script

echo "Cleaning up Docker resources..."

# Stop all running containers
docker stop $(docker ps -aq) 2>/dev/null || true

# Remove all containers
docker rm $(docker ps -aq) 2>/dev/null || true

# Remove all images
docker rmi $(docker images -q) 2>/dev/null || true

# Remove all volumes
docker volume prune -f

# Remove all networks
docker network prune -f

# Clean build cache
docker builder prune -af

echo "Docker cleanup complete!"
EOF

chmod +x "/home/$SUDO_USER/docker-cleanup.sh"

echo ""
echo "=========================================="
echo "Container setup complete!"
echo "=========================================="
echo ""

if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "4" ]]; then
    echo "Docker Engine installed!"
    echo "  - Version: $(docker --version 2>/dev/null || echo 'Not running')"
    echo "  - User '$SUDO_USER' added to docker group"
    echo "  - Log out and back in for group changes to take effect"
    echo ""
fi

if [[ "$CHOICE" == "3" ]] || [[ "$CHOICE" == "4" ]]; then
    echo "Podman installed!"
    echo "  - Version: $(podman --version)"
    echo "  - Configured for rootless mode"
    echo ""
fi

echo "Quick start:"
if [[ "$CHOICE" == "2" ]] || [[ "$CHOICE" == "4" ]]; then
    echo "  docker run hello-world    # Test Docker"
    echo "  docker ps                 # List running containers"
    echo "  docker compose up         # Start compose project"
fi
if [[ "$CHOICE" == "3" ]] || [[ "$CHOICE" == "4" ]]; then
    echo "  podman run hello-world    # Test Podman"
    echo "  podman ps                 # List running containers"
fi
echo ""
echo "Templates created:"
echo "  ~/docker-compose-template.yml"
echo "  ~/.env-template"
echo "  ~/docker-cleanup.sh"
echo ""
echo "IMPORTANT: Log out and back in for group changes to take effect!"
echo ""
