#!/bin/bash

# Post-install configuration script
# Final tweaks and setup

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[POST-INSTALL]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# ====== Git Configuration ======
log_info "Setting up Git..."
if [ -z "$(git config --global user.name)" ]; then
    read -p "Enter your Git username: " git_name
    git config --global user.name "$git_name"
fi

if [ -z "$(git config --global user.email)" ]; then
    read -p "Enter your Git email: " git_email
    git config --global user.email "$git_email"
fi

git config --global init.defaultBranch main
git config --global pull.rebase false
git config --global core.editor nvim

log_info "Git configured"

# ====== SSH Key Generation ======
if [ ! -f "$HOME/.ssh/id_ed25519" ]; then
    log_info "Generating SSH key..."
    read -p "Enter your email for SSH key: " ssh_email
    ssh-keygen -t ed25519 -C "$ssh_email" -f "$HOME/.ssh/id_ed25519" -N ""
    log_info "SSH key generated at ~/.ssh/id_ed25519"
    log_info "Public key:"
    cat "$HOME/.ssh/id_ed25519.pub"
else
    log_info "SSH key already exists"
fi

# ====== Tmux Plugin Manager ======
log_info "Installing Tmux Plugin Manager (TPM)..."
if [ ! -d "$HOME/.config/tmux/plugins/tpm" ]; then
    git clone https://github.com/tmux-plugins/tpm "$HOME/.config/tmux/plugins/tpm"
    log_info "TPM installed. Press prefix + I in tmux to install plugins"
else
    log_info "TPM already installed"
fi

# ====== Neovim Plugin Setup ======
log_info "Neovim will install plugins on first launch"
log_info "Run 'nvim' and plugins will auto-install via lazy.nvim"

# ====== RTL-SDR Udev Rules ======
log_info "Setting up RTL-SDR udev rules..."
sudo tee /etc/udev/rules.d/20-rtlsdr.rules > /dev/null <<'EOF'
# RTL-SDR
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2832", MODE="0666"
SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2838", MODE="0666"
EOF

sudo udevadm control --reload-rules
sudo udevadm trigger

log_info "RTL-SDR udev rules installed"

# ====== Create common directories ======
log_info "Creating user directories..."
mkdir -p "$HOME/Pictures/screenshots"
mkdir -p "$HOME/Documents/sdr"
mkdir -p "$HOME/Downloads"
mkdir -p "$HOME/Projects"
mkdir -p "$HOME/.local/bin"

# ====== Sway Desktop Entry ======
log_info "Creating Sway desktop entry..."
sudo tee /usr/share/wayland-sessions/sway.desktop > /dev/null <<'EOF'
[Desktop Entry]
Name=Sway
Comment=An i3-compatible Wayland compositor
Exec=sway
Type=Application
DesktopNames=sway
EOF

# ====== Gruvbox GTK Theme (optional) ======
log_info "Setting up GTK theme..."
mkdir -p "$HOME/.config/gtk-3.0"
cat > "$HOME/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=Sans 10
gtk-cursor-theme-name=Adwaita
gtk-cursor-theme-size=24
gtk-toolbar-style=GTK_TOOLBAR_BOTH_HORIZ
gtk-toolbar-icon-size=GTK_ICON_SIZE_LARGE_TOOLBAR
gtk-button-images=1
gtk-menu-images=1
gtk-enable-event-sounds=1
gtk-enable-input-feedback-sounds=0
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintfull
gtk-xft-rgba=rgb
EOF

# ====== Starship Configuration ======
log_info "Creating Starship prompt config..."
mkdir -p "$HOME/.config"
cat > "$HOME/.config/starship.toml" <<'EOF'
# Starship prompt - Gruvbox theme

format = """
[╭─](bold green)$username$hostname$directory$git_branch$git_status
[╰─](bold green)$character"""

[character]
success_symbol = "[➜](bold green)"
error_symbol = "[➜](bold red)"

[username]
show_always = true
style_user = "bold yellow"
style_root = "bold red"
format = "[$user]($style) "

[hostname]
ssh_only = false
style = "bold blue"
format = "[@$hostname]($style) "

[directory]
style = "bold cyan"
truncation_length = 3
truncate_to_repo = true
format = "[$path]($style)[$read_only]($read_only_style) "

[git_branch]
symbol = " "
style = "bold purple"
format = "[$symbol$branch]($style) "

[git_status]
style = "bold red"
format = "([$all_status$ahead_behind]($style) )"

[battery]
full_symbol = "🔋"
charging_symbol = "⚡"
discharging_symbol = "💀"
[[battery.display]]
threshold = 30
style = "bold red"
EOF

# ====== Environment Variables ======
log_info "Setting up environment variables..."
if ! grep -q "export XDG_CURRENT_DESKTOP=sway" "$HOME/.bash_profile" 2>/dev/null; then
    echo 'export XDG_CURRENT_DESKTOP=sway' >> "$HOME/.bash_profile"
    echo 'export XDG_SESSION_TYPE=wayland' >> "$HOME/.bash_profile"
fi

# ====== Firefox Wayland Support ======
log_info "Enabling Firefox Wayland support..."
mkdir -p "$HOME/.config/environment.d"
cat > "$HOME/.config/environment.d/wayland.conf" <<'EOF'
MOZ_ENABLE_WAYLAND=1
EOF

# ====== System tweaks ======
log_info "Applying system tweaks..."

# Increase file watchers for development
echo "fs.inotify.max_user_watches=524288" | sudo tee -a /etc/sysctl.conf > /dev/null
sudo sysctl -p > /dev/null 2>&1 || true

# ====== Battery optimization ======
log_info "Setting up power management..."
if command -v tlp &> /dev/null; then
    sudo systemctl enable tlp
    sudo systemctl start tlp
    log_info "TLP power management enabled"
else
    log_warn "TLP not installed. Consider: sudo apt install tlp"
fi

# ====== Helpful info ======
log_info "Creating SDR cheat sheet..."
cat > "$HOME/Documents/sdr/sdr-cheatsheet.md" <<'EOF'
# SDR Cheat Sheet for uConsole

## Quick Commands

### General
- `sdr` - Launch SDR++
- `adsb` - Monitor aircraft (ADS-B at 1090 MHz)
- `ais` - Monitor ships (AIS at 161.975/162.025 MHz)
- `rtl-test` - Test RTL-SDR dongle
- `rtl-calibrate` - Calibrate PPM offset

### Common Frequencies
- **Aircraft (ADS-B)**: 1090 MHz
- **NOAA Weather Satellites**: 137.1, 137.62, 137.9125 MHz
- **AIS (Ships)**: 161.975, 162.025 MHz
- **Weather Radio**: 162.400-162.550 MHz
- **FM Radio**: 88-108 MHz
- **Air Band**: 118-137 MHz
- **ISS**: 145.8 MHz (FM voice)

### SDR++ Tips
1. Set gain to 40-50 for most applications
2. Use "Automatic Gain Control" for weak signals
3. Enable "Noise Blanker" for urban environments
4. Use "Frequency Manager" to save favorites

### Troubleshooting
- No dongle detected: `rtl_test`
- Permission issues: Check udev rules
- Poor reception: Adjust gain, check antenna
- Frequency drift: Calibrate PPM offset

## Weather Satellite Reception
1. Find pass times: https://www.n2yo.com
2. Start recording 2 minutes before pass
3. Use WX decoders for images

## Resources
- RTL-SDR Blog: https://www.rtl-sdr.com
- Signal ID Wiki: https://www.sigidwiki.com
EOF

log_info "Cheat sheet created at ~/Documents/sdr/sdr-cheatsheet.md"

# ====== Final message ======
echo ""
log_info "Post-install configuration complete!"
echo ""
log_info "Recommended next steps:"
echo "  1. Reboot your system"
echo "  2. Select 'Sway' at login"
echo "  3. Press Super+Return to open terminal"
echo "  4. Run 'nvim' to complete plugin installation"
echo "  5. In tmux, press Ctrl+a then I to install plugins"
echo ""
log_info "Documentation:"
echo "  - Sway config: ~/.config/sway/config"
echo "  - Key bindings: Super+? (if which-key installed)"
echo "  - SDR cheat sheet: ~/Documents/sdr/sdr-cheatsheet.md"
echo ""
