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
    libtool \
    software-properties-common

# Step 2.5: Add SDR repositories for pre-built packages
log_step "[2.5/8] Adding SDR repositories..."

# Add osmocom PPA (has rtl-sdr, dump1090, etc)
if ! grep -q "osmocom" /etc/apt/sources.list /etc/apt/sources.list.d/*.list 2>/dev/null; then
    log_info "Adding osmocom PPA for RTL-SDR packages..."
    sudo add-apt-repository -y ppa:osmocom/rtl-sdr 2>/dev/null || log_warn "Could not add osmocom PPA"
fi

# Add myriadrf PPA (has SoapySDR, etc)
if ! grep -q "myriadrf" /etc/apt/sources.list /etc/apt/sources.list.d/*.list 2>/dev/null; then
    log_info "Adding myriadrf PPA for SDR packages..."
    sudo add-apt-repository -y ppa:myriadrf/drivers 2>/dev/null || log_warn "Could not add myriadrf PPA"
fi

# Update after adding repos
log_info "Updating package lists..."
sudo apt update

# Step 2.6: Install Iosevka Nerd Font
log_step "[2.6/8] Installing Iosevka Nerd Font..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

if [ ! -f "$FONT_DIR/IosevkaNerdFont-Regular.ttf" ]; then
    log_info "Downloading Iosevka Nerd Font..."
    FONT_VERSION="v3.1.1"
    FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/download/${FONT_VERSION}/Iosevka.zip"
    
    cd /tmp
    wget -q "$FONT_URL" -O Iosevka.zip || log_warn "Could not download font"
    
    if [ -f "Iosevka.zip" ]; then
        unzip -q -o Iosevka.zip -d "$FONT_DIR/"
        rm Iosevka.zip
        fc-cache -f
        log_info "Iosevka Nerd Font installed"
    fi
else
    log_info "Iosevka Nerd Font already installed"
fi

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

# Step 5: Install additional SDR tools from repos
log_step "[5/8] Installing SDR tools from repositories..."
log_info "Everything installs from repos - no building from source!"

# Try to install additional SDR tools if available
log_info "Checking for additional SDR packages..."

# Try SDR++ if available (newer Ubuntu/Debian)
if apt-cache show sdrpp &>/dev/null 2>&1; then
    log_info "Installing SDR++..."
    sudo apt install -y sdrpp || log_warn "Could not install sdrpp"
else
    log_warn "SDR++ not in repos - you can install manually later"
fi

# Try rtl_433 if available
if apt-cache show rtl-433 &>/dev/null 2>&1; then
    log_info "Installing rtl_433..."
    sudo apt install -y rtl-433 || log_warn "Could not install rtl_433"
else
    log_warn "rtl_433 not in repos - will install via pip"
    pip3 install --user rtl_433 2>/dev/null || true
fi

log_info "SDR tools installation complete!"
log_info "Most tools installed from repos (fast!)"

# Step 6: Install additional tools via cargo
log_step "[6/8] Installing additional modern tools..."
if command -v cargo &> /dev/null; then
    log_info "Installing starship prompt..."
    cargo install starship --locked 2>/dev/null || true
    
    # These are small and fast to install
    log_info "Installing additional Rust tools..."
    cargo install zellij --locked 2>/dev/null || log_warn "Could not install zellij"
else
    log_warn "Rust not installed, skipping cargo tools"
    log_info "To install Rust: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh"
fi

# Step 7: Stow dotfiles
log_step "[7/8] Creating symlinks for dotfiles..."

# Create SDR helper scripts first
log_info "Creating SDR helper scripts..."
bash "$SCRIPT_DIR/create-sdr-scripts.sh"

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

# Set up Sway environment FIRST
log_info "Setting up Sway environment variables..."
mkdir -p "$HOME/.config/sway"

cat > "$HOME/.config/sway/env" << 'ENVEOF'
# Sway environment variables

# Set XDG runtime directory if not set
if [ -z "$XDG_RUNTIME_DIR" ]; then
    export XDG_RUNTIME_DIR=/run/user/$(id -u)
fi

# Set WLR runtime directory
export WLR_RUNTIME_DIR="$XDG_RUNTIME_DIR"

# For better compatibility
export WLR_RENDERER=gles2
export WLR_NO_HARDWARE_CURSORS=1

# Enable Wayland for apps
export MOZ_ENABLE_WAYLAND=1
export QT_QPA_PLATFORM=wayland
export SDL_VIDEODRIVER=wayland
export _JAVA_AWT_WM_NONREPARENTING=1
ENVEOF

# Add to bashrc
if ! grep -q "sway/env" "$HOME/.bashrc"; then
    echo "" >> "$HOME/.bashrc"
    echo "# Source Sway environment" >> "$HOME/.bashrc"
    echo '[ -f ~/.config/sway/env ] && source ~/.config/sway/env' >> "$HOME/.bashrc"
fi

# Create launcher
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/start-sway" << 'STARTEOF'
#!/bin/bash
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export WLR_RUNTIME_DIR="$XDG_RUNTIME_DIR"
export WLR_RENDERER=gles2
export WLR_NO_HARDWARE_CURSORS=1
mkdir -p "$XDG_RUNTIME_DIR"
chmod 0700 "$XDG_RUNTIME_DIR"
exec sway
STARTEOF
chmod +x "$HOME/.local/bin/start-sway"

# Add user to groups
log_info "Adding user to video, input, render groups..."
sudo usermod -aG video,input,render "$USER" 2>/dev/null || log_warn "Could not add to groups"

bash "$SCRIPT_DIR/post-install.sh"

# Final message
echo ""
log_step "Setup Complete! 🎉"
echo ""
log_info "IMPORTANT: Log out and log back in for group permissions!"
echo ""
log_info "To start Sway:"
echo "  start-sway       - Recommended (sets environment)"
echo "  sway             - Also works (environment auto-set)"
echo ""
log_warn "DO NOT run 'sudo sway' - it will fail!"
echo ""
log_info "Key bindings (Alt key, not Super):"
echo "  Alt+Return       - Terminal (foot)"
echo "  Alt+d            - App launcher (rofi)"
echo "  Alt+Shift+q      - Close window"
echo "  Alt+[1-9]        - Switch workspace"
echo "  Alt+Shift+c      - Reload Sway config"
echo ""
log_info "SDR Commands:"
echo "  sdr              - Launch SDR"
echo "  adsb             - Track aircraft (dump1090)"
echo "  ais              - Track ships"
echo "  decode433        - 433MHz decoder"
echo ""
log_info "Check QUICKREF.txt for full reference!"
echo ""
log_info "SDR Tools installed:"
echo "  - SDR++          (run: sdrpp)"
echo "  - dump1090       (run: dump1090-monitor)"
echo "  - rtl_ais        (in ~/.local/bin/)"
echo "  - gqrx           (if available in repos)"
echo ""
log_warn "Old configs backed up to: $backup_dir"
echo ""
