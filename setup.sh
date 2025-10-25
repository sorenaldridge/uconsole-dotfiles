#!/bin/bash

# uConsole Dotfiles Setup Script
# Optimized for ClockworkOS/Debian-based systems

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

log_step() {
    echo -e "\n${BLUE}==>${NC} ${GREEN}$1${NC}\n"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    log_error "Please don't run as root. Script will ask for sudo when needed."
    exit 1
fi

DOTFILES_DIR="$HOME/dotfiles"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log_info "Starting uConsole setup..."
log_info "Dotfiles directory: $SCRIPT_DIR"

# Step 1: System Update
log_step "[1/8] Updating system packages..."
sudo apt update
sudo apt upgrade -y

# Step 2: Install essential build tools
log_step "[2/8] Installing essential build tools..."
sudo apt install -y \
    build-essential \
    git \
    curl \
    wget \
    cmake \
    pkg-config \
    stow \
    autoconf \
    automake \
    libtool

# Step 3: Install packages from list
log_step "[3/8] Installing packages from packages.txt..."
if [ -f "$SCRIPT_DIR/packages.txt" ]; then
    while IFS= read -r package; do
        # Skip empty lines and comments
        [[ -z "$package" || "$package" =~ ^#.*$ ]] && continue
        log_info "Installing $package..."
        sudo apt install -y "$package" || log_warn "Failed to install $package"
    done < "$SCRIPT_DIR/packages.txt"
else
    log_error "packages.txt not found!"
    exit 1
fi

# Step 4: Install Rust (needed for some modern tools)
log_step "[4/8] Installing Rust..."
if ! command -v cargo &> /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    log_info "Rust installed successfully"
else
    log_info "Rust already installed"
fi

# Step 5: Build and install from source
log_step "[5/8] Building programs from source..."
bash "$SCRIPT_DIR/build-from-source.sh"

# Step 6: Install additional tools via cargo/other
log_step "[6/8] Installing additional modern tools..."
if command -v cargo &> /dev/null; then
    log_info "Installing bat (better cat)..."
    cargo install bat --locked || true
    
    log_info "Installing ripgrep (better grep)..."
    cargo install ripgrep --locked || true
    
    log_info "Installing fd-find (better find)..."
    cargo install fd-find --locked || true
    
    log_info "Installing starship (prompt)..."
    cargo install starship --locked || true
fi

# Step 7: Stow dotfiles
log_step "[7/8] Creating symlinks for dotfiles..."
cd "$SCRIPT_DIR"

# Backup existing configs
backup_dir="$HOME/.config-backup-$(date +%Y%m%d-%H%M%S)"
log_info "Creating backup at $backup_dir"
mkdir -p "$backup_dir"

# List of packages to stow
PACKAGES=(
    "bash"
    "nvim"
    "tmux"
    "sway"
    "waybar"
    "foot"
    "rofi"
)

for package in "${PACKAGES[@]}"; do
    if [ -d "$package" ]; then
        log_info "Stowing $package..."
        # Backup existing config if it exists
        if [ -e "$HOME/.config/$package" ] && [ ! -L "$HOME/.config/$package" ]; then
            mv "$HOME/.config/$package" "$backup_dir/"
        fi
        stow -v "$package" 2>&1 | grep -v "BUG in find_stowed_path" || true
    fi
done

# Step 8: Post-install configuration
log_step "[8/8] Running post-install configuration..."
bash "$SCRIPT_DIR/post-install.sh"

# Final message
echo ""
log_step "Setup Complete! 🎉"
echo ""
log_info "Next steps:"
echo "  1. Logout and select 'Sway' at login screen"
echo "  2. Or run 'sway' from TTY"
echo "  3. Press Super+Return for terminal"
echo "  4. Press Super+d for app launcher"
echo ""
log_info "Key bindings:"
echo "  Super+Return     - Terminal (foot)"
echo "  Super+d          - App launcher (rofi)"
echo "  Super+Shift+q    - Close window"
echo "  Super+[1-9]      - Switch workspace"
echo "  Super+Shift+c    - Reload Sway config"
echo "  Super+Shift+e    - Exit Sway"
echo ""
log_info "SDR Tools installed:"
echo "  - SDR++          (run: sdrpp)"
echo "  - dump1090       (run: dump1090-monitor)"
echo "  - rtl_ais        (in ~/.local/bin/)"
echo "  - gqrx           (if available in repos)"
echo ""
log_warn "Old configs backed up to: $backup_dir"
echo ""
