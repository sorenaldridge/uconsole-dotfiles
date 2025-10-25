#!/bin/bash

# Installation verification script
# Checks if all components are properly installed

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

check_pass=0
check_fail=0

check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "${GREEN}✓${NC} $2"
        ((check_pass++))
        return 0
    else
        echo -e "${RED}✗${NC} $2"
        ((check_fail++))
        return 1
    fi
}

check_file() {
    if [ -f "$1" ]; then
        echo -e "${GREEN}✓${NC} $2"
        ((check_pass++))
        return 0
    else
        echo -e "${RED}✗${NC} $2"
        ((check_fail++))
        return 1
    fi
}

check_dir() {
    if [ -d "$1" ]; then
        echo -e "${GREEN}✓${NC} $2"
        ((check_pass++))
        return 0
    else
        echo -e "${RED}✗${NC} $2"
        ((check_fail++))
        return 1
    fi
}

echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║      uConsole Dotfiles Installation Verification        ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
echo ""

echo -e "${YELLOW}Checking Core System Tools...${NC}"
check_command "sway" "Sway window manager"
check_command "waybar" "Waybar status bar"
check_command "foot" "Foot terminal"
check_command "rofi" "Rofi launcher"
check_command "mako" "Mako notifications"
echo ""

echo -e "${YELLOW}Checking Terminal Tools...${NC}"
check_command "nvim" "Neovim"
check_command "tmux" "Tmux"
check_command "htop" "htop"
check_command "neofetch" "neofetch"
echo ""

echo -e "${YELLOW}Checking Modern CLI Tools...${NC}"
check_command "bat" "bat (better cat)"
check_command "rg" "ripgrep (better grep)"
check_command "fd" "fd-find (better find)"
check_command "starship" "Starship prompt"
echo ""

echo -e "${YELLOW}Checking SDR Tools...${NC}"
check_command "sdrpp" "SDR++"
check_command "rtl_test" "RTL-SDR tools"
check_command "rtl_433" "rtl_433 decoder"
check_command "kal" "kalibrate-rtl"
check_file "$HOME/.local/bin/dump1090" "dump1090"
check_file "$HOME/.local/bin/rtl_ais" "rtl_ais"
echo ""

echo -e "${YELLOW}Checking SDR Helper Scripts...${NC}"
check_file "$HOME/.local/bin/adsb-monitor" "ADS-B monitor script"
check_file "$HOME/.local/bin/ais-monitor" "AIS monitor script"
check_file "$HOME/.local/bin/weather-sat" "Weather satellite script"
check_file "$HOME/.local/bin/rtl-calibrate" "RTL calibration script"
echo ""

echo -e "${YELLOW}Checking Configuration Files...${NC}"
check_file "$HOME/.config/sway/config" "Sway config"
check_file "$HOME/.config/waybar/config" "Waybar config"
check_file "$HOME/.config/foot/foot.ini" "Foot config"
check_file "$HOME/.config/rofi/config.rasi" "Rofi config"
check_file "$HOME/.config/nvim/init.lua" "Neovim config"
check_file "$HOME/.config/tmux/tmux.conf" "Tmux config"
check_file "$HOME/.bashrc" "Bash config"
echo ""

echo -e "${YELLOW}Checking Directories...${NC}"
check_dir "$HOME/.local/bin" "Local bin directory"
check_dir "$HOME/Pictures/screenshots" "Screenshots directory"
check_dir "$HOME/Documents/sdr" "SDR documents directory"
check_dir "$HOME/.config/tmux/plugins/tpm" "Tmux plugin manager"
echo ""

echo -e "${YELLOW}Checking RTL-SDR Setup...${NC}"
if [ -f "/etc/udev/rules.d/20-rtlsdr.rules" ]; then
    echo -e "${GREEN}✓${NC} RTL-SDR udev rules installed"
    ((check_pass++))
else
    echo -e "${RED}✗${NC} RTL-SDR udev rules missing"
    ((check_fail++))
fi

if lsusb | grep -q "RTL"; then
    echo -e "${GREEN}✓${NC} RTL-SDR device detected"
    ((check_pass++))
else
    echo -e "${YELLOW}⚠${NC} RTL-SDR device not detected (might not be plugged in)"
fi
echo ""

echo -e "${YELLOW}Checking Symlinks...${NC}"
if [ -L "$HOME/.bashrc" ]; then
    echo -e "${GREEN}✓${NC} .bashrc is symlinked"
    ((check_pass++))
else
    echo -e "${YELLOW}⚠${NC} .bashrc is not symlinked (this is okay if you didn't stow bash)"
fi

if [ -L "$HOME/.config/nvim/init.lua" ]; then
    echo -e "${GREEN}✓${NC} Neovim config is symlinked"
    ((check_pass++))
else
    echo -e "${YELLOW}⚠${NC} Neovim config is not symlinked"
fi
echo ""

# Summary
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}Passed: $check_pass${NC}"
echo -e "${RED}Failed: $check_fail${NC}"
echo ""

if [ $check_fail -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! Your setup is complete.${NC}"
    echo ""
    echo -e "${BLUE}Next steps:${NC}"
    echo "  1. Logout and select 'Sway' at login"
    echo "  2. Press Super+Return to open terminal"
    echo "  3. Run 'nvim' to complete plugin installation"
    echo "  4. In tmux, press Ctrl+a then I to install plugins"
    echo ""
    echo -e "${BLUE}Quick tips:${NC}"
    echo "  • Super+d for app launcher"
    echo "  • Super+s to launch SDR++"
    echo "  • Super+a for ADS-B monitoring"
    echo "  • cat ~/dotfiles/QUICKREF.txt for full reference"
    exit 0
else
    echo -e "${YELLOW}⚠ Some checks failed. Review the output above.${NC}"
    echo ""
    echo -e "${BLUE}Common fixes:${NC}"
    echo "  • Re-run ./setup.sh if packages are missing"
    echo "  • Re-run ./build-from-source.sh for SDR tools"
    echo "  • Run 'stow <package>' from ~/dotfiles for configs"
    echo "  • Check the troubleshooting section in README.md"
    exit 1
fi
