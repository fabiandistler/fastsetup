#!/usr/bin/env bash
# GPU/CUDA Setup - 2025 Edition
# Installs NVIDIA CUDA toolkit and libraries for WSL
set -Eeuo pipefail

# Check if running as root
if [[ $(id -u) -ne 0 ]] || [[ -z ${SUDO_USER:-} ]]; then
    echo "Please run with sudo: sudo $0"
    exit 1
fi

# Check if running on WSL
if ! grep -qi Microsoft /proc/version && ! grep -qi WSL /proc/version; then
    echo "This script is designed for WSL. Exiting."
    exit 1
fi

echo "=========================================="
echo "GPU/CUDA Setup for WSL - 2025 Edition"
echo "=========================================="
echo ""
echo "This script will install NVIDIA CUDA toolkit for GPU acceleration in WSL."
echo ""
echo "Prerequisites:"
echo "  - Windows 11 or Windows 10 21H2+"
echo "  - NVIDIA GPU (RTX, GTX, or Tesla series)"
echo "  - Latest NVIDIA drivers installed on Windows"
echo "  - WSL2 (not WSL1)"
echo ""
read -p "Do you have these prerequisites? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Please ensure prerequisites are met first."
    echo "Install NVIDIA drivers: https://www.nvidia.com/Download/index.aspx"
    exit 1
fi

# Detect Ubuntu version
UBUNTU_VERSION=$(lsb_release -rs)
UBUNTU_CODENAME=$(lsb_release -cs)

echo ""
echo "Detected Ubuntu $UBUNTU_VERSION ($UBUNTU_CODENAME)"
echo ""

# Choose CUDA version
echo "Choose CUDA version to install:"
echo "  1) CUDA 12.6 (latest, recommended for RTX 40xx series)"
echo "  2) CUDA 12.0 (stable, good compatibility)"
echo "  3) CUDA 11.8 (older, better compatibility with some frameworks)"
echo ""
read -p "Enter choice [1-3] (default: 1): " CUDA_CHOICE
CUDA_CHOICE=${CUDA_CHOICE:-1}

case "$CUDA_CHOICE" in
    1)
        CUDA_VERSION="12.6"
        CUDA_REPO="12-6"
        ;;
    2)
        CUDA_VERSION="12.0"
        CUDA_REPO="12-0"
        ;;
    3)
        CUDA_VERSION="11.8"
        CUDA_REPO="11-8"
        ;;
    *)
        echo "Invalid choice. Exiting."
        exit 1
        ;;
esac

echo ""
echo "Installing CUDA $CUDA_VERSION..."
echo ""

# Remove old CUDA installations
echo "Removing old CUDA installations..."
apt-get --purge remove -y "cuda*" "nvidia*" 2>/dev/null || true

# Install prerequisites
apt-fast install -yq \
    build-essential \
    linux-headers-$(uname -r) \
    dkms

# Add NVIDIA package repository
echo "Adding NVIDIA CUDA repository..."
wget https://developer.download.nvidia.com/compute/cuda/repos/ubuntu$(echo $UBUNTU_VERSION | tr -d '.')/x86_64/cuda-keyring_1.1-1_all.deb
dpkg -i cuda-keyring_1.1-1_all.deb
rm cuda-keyring_1.1-1_all.deb

apt-get update

# Install CUDA toolkit
echo "Installing CUDA toolkit..."
apt-fast install -yq cuda-toolkit-${CUDA_REPO}

# Install cuDNN (deep learning library)
echo ""
read -p "Install cuDNN (NVIDIA Deep Learning library)? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "Installing cuDNN..."
    apt-fast install -yq libcudnn8 libcudnn8-dev
fi

# Install NCCL (multi-GPU communication)
echo ""
read -p "Install NCCL (multi-GPU library)? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo "Installing NCCL..."
    apt-fast install -yq libnccl2 libnccl-dev
fi

# Install TensorRT (inference optimization)
echo ""
read -p "Install TensorRT (inference optimization)? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Installing TensorRT..."
    apt-fast install -yq tensorrt python3-libnvinfer-dev
fi

# Set up environment variables
echo "Configuring environment variables..."

CUDA_ENV="
# CUDA environment - Added by fastsetup
export CUDA_HOME=/usr/local/cuda
export PATH=\$CUDA_HOME/bin:\$PATH
export LD_LIBRARY_PATH=\$CUDA_HOME/lib64:\$LD_LIBRARY_PATH
export CUDA_VISIBLE_DEVICES=0

# cuDNN
export CUDNN_PATH=\$CUDA_HOME

# For better GPU memory management
export TF_FORCE_GPU_ALLOW_GROWTH=true
export PYTORCH_CUDA_ALLOC_CONF=max_split_size_mb:512
"

if ! grep -q "CUDA environment - Added by fastsetup" /home/$SUDO_USER/.bashrc 2>/dev/null; then
    sudo -u "$SUDO_USER" bash -c "echo '$CUDA_ENV' >> /home/$SUDO_USER/.bashrc"
fi

# Create symbolic link to CUDA
ln -sf /usr/local/cuda-${CUDA_VERSION%.*} /usr/local/cuda 2>/dev/null || true

# Install Python GPU libraries
echo ""
read -p "Install Python GPU libraries (PyTorch, TensorFlow)? (Y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Nn]$ ]]; then
    echo ""
    echo "Choose deep learning framework:"
    echo "  1) PyTorch (recommended for research)"
    echo "  2) TensorFlow (recommended for production)"
    echo "  3) Both PyTorch and TensorFlow"
    echo "  4) JAX (Google's framework)"
    echo "  5) All of the above"
    echo ""
    read -p "Enter choice [1-5] (default: 1): " DL_CHOICE
    DL_CHOICE=${DL_CHOICE:-1}

    # Create a conda environment for GPU work
    if command -v conda &> /dev/null || command -v mamba &> /dev/null; then
        echo "Creating GPU conda environment..."
        CONDA_CMD="mamba"
        if ! command -v mamba &> /dev/null; then
            CONDA_CMD="conda"
        fi

        sudo -u "$SUDO_USER" $CONDA_CMD create -n gpu python=3.11 -y || true
    fi

    case "$DL_CHOICE" in
        1)
            echo "Installing PyTorch with CUDA support..."
            if [[ "$CUDA_VERSION" == "12"* ]]; then
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
            else
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
            fi
            ;;
        2)
            echo "Installing TensorFlow with CUDA support..."
            sudo -u "$SUDO_USER" pip3 install tensorflow[and-cuda]
            ;;
        3)
            echo "Installing both PyTorch and TensorFlow..."
            if [[ "$CUDA_VERSION" == "12"* ]]; then
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
            else
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
            fi
            sudo -u "$SUDO_USER" pip3 install tensorflow[and-cuda]
            ;;
        4)
            echo "Installing JAX with CUDA support..."
            sudo -u "$SUDO_USER" pip3 install --upgrade "jax[cuda12]"
            ;;
        5)
            echo "Installing all frameworks..."
            if [[ "$CUDA_VERSION" == "12"* ]]; then
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
            else
                sudo -u "$SUDO_USER" pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118
            fi
            sudo -u "$SUDO_USER" pip3 install tensorflow[and-cuda]
            sudo -u "$SUDO_USER" pip3 install --upgrade "jax[cuda12]"
            ;;
    esac

    # Install additional GPU-accelerated libraries
    echo "Installing additional GPU libraries..."
    sudo -u "$SUDO_USER" pip3 install \
        cupy-cuda12x \
        numba \
        rapids-singlecell \
        dask-cuda
fi

# Create GPU test script
sudo -u "$SUDO_USER" cat > "/home/$SUDO_USER/test-gpu.py" <<'EOF'
#!/usr/bin/env python3
"""
GPU Test Script - Check CUDA availability
"""
import sys

def test_cuda():
    print("=" * 60)
    print("GPU/CUDA Test")
    print("=" * 60)
    print()

    # Test PyTorch
    try:
        import torch
        print(f"PyTorch version: {torch.__version__}")
        print(f"CUDA available: {torch.cuda.is_available()}")
        if torch.cuda.is_available():
            print(f"CUDA version: {torch.version.cuda}")
            print(f"cuDNN version: {torch.backends.cudnn.version()}")
            print(f"Number of GPUs: {torch.cuda.device_count()}")
            for i in range(torch.cuda.device_count()):
                print(f"  GPU {i}: {torch.cuda.get_device_name(i)}")
                props = torch.cuda.get_device_properties(i)
                print(f"    Memory: {props.total_memory / 1024**3:.2f} GB")
        print()
    except ImportError:
        print("PyTorch not installed")
        print()

    # Test TensorFlow
    try:
        import tensorflow as tf
        print(f"TensorFlow version: {tf.__version__}")
        gpus = tf.config.list_physical_devices('GPU')
        print(f"GPUs available: {len(gpus)}")
        for gpu in gpus:
            print(f"  {gpu}")
        print()
    except ImportError:
        print("TensorFlow not installed")
        print()

    # Test JAX
    try:
        import jax
        print(f"JAX version: {jax.__version__}")
        print(f"JAX devices: {jax.devices()}")
        print()
    except ImportError:
        print("JAX not installed")
        print()

    # Test CuPy
    try:
        import cupy as cp
        print(f"CuPy version: {cp.__version__}")
        print(f"CUDA version (CuPy): {cp.cuda.runtime.runtimeGetVersion()}")
        print()
    except ImportError:
        print("CuPy not installed")
        print()

    print("=" * 60)

if __name__ == "__main__":
    test_cuda()
EOF

chmod +x "/home/$SUDO_USER/test-gpu.py"

# Cleanup
apt -qy autoremove
apt -qy autoclean

echo ""
echo "=========================================="
echo "GPU/CUDA setup complete!"
echo "=========================================="
echo ""
echo "Installed:"
echo "  - CUDA Toolkit $CUDA_VERSION"
echo "  - cuDNN (if selected)"
echo "  - NCCL (if selected)"
echo "  - Python GPU libraries (if selected)"
echo ""
echo "Environment variables added to ~/.bashrc"
echo ""
echo "Next steps:"
echo "  1. Reload your shell: source ~/.bashrc"
echo "  2. Test CUDA: nvidia-smi"
echo "  3. Test Python GPU: python3 ~/test-gpu.py"
echo ""
echo "Useful commands:"
echo "  nvidia-smi              # Show GPU status"
echo "  nvcc --version          # Show CUDA compiler version"
echo "  python3 ~/test-gpu.py   # Test GPU in Python"
echo ""
echo "Documentation:"
echo "  - CUDA: https://docs.nvidia.com/cuda/"
echo "  - PyTorch: https://pytorch.org/get-started/locally/"
echo "  - TensorFlow: https://www.tensorflow.org/install/gpu"
echo ""
echo "Note: You may need to restart WSL for changes to take full effect."
echo "  Run in PowerShell: wsl --shutdown"
echo ""
