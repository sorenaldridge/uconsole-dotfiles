# uConsole Dotfiles

Complete dotfiles setup for uConsole with ClockworkOS, optimized for RTL-SDR operations and cyberdeck aesthetics.

## 🎨 Theme

**Gruvbox Dark** - Applied consistently across:
- Sway window manager
- Waybar status bar
- Foot terminal
- Neovim
- Tmux
- Rofi launcher
- GTK applications

## 🛠️ What's Included

### Window Manager
- **Sway** - i3-compatible Wayland compositor
- **Waybar** - Customizable status bar
- **Rofi** - Application launcher
- **Mako** - Notification daemon

### Terminal & Shell
- **Foot** - Fast, lightweight Wayland terminal
- **Bash** with custom config and SDR aliases
- **Tmux** with vim-style bindings
- **Starship** - Modern, minimal prompt

### Development
- **Neovim** with:
  - Lazy.nvim plugin manager
  - LSP support (Lua, Python, Bash)
  - Treesitter syntax highlighting
  - Telescope fuzzy finder
  - File tree, statusline, git integration
- **Modern CLI tools** (via cargo):
  - bat (better cat)
  - ripgrep (better grep)
  - fd (better find)

### SDR Tools
- **SDR++** - Modern SDR software
- **dump1090** - ADS-B decoder (aircraft tracking)
- **rtl_ais** - AIS decoder (ship tracking)
- **rtl_433** - 433MHz decoder
- **kalibrate-rtl** - PPM calibration
- Helper scripts for common tasks

## 📦 Installation

### Quick Start

```bash
# Clone this repository
git clone https://github.com/yourusername/uconsole-dotfiles.git ~/dotfiles

# Run the setup script
cd ~/dotfiles
chmod +x setup.sh build-from-source.sh post-install.sh
./setup.sh
```

The setup script will:
1. Update system packages
2. Install all dependencies
3. Build SDR tools from source
4. Install modern CLI tools via cargo
5. Create symlinks with GNU Stow
6. Run post-install configuration

**Note**: The build process may take 30-60 minutes on the uConsole's ARM processor.

### Manual Installation

If you prefer to install step-by-step:

```bash
# 1. Install packages
sudo apt update && sudo apt upgrade -y
cat packages.txt | xargs sudo apt install -y

# 2. Build from source
./build-from-source.sh

# 3. Symlink configs
cd ~/dotfiles
stow bash nvim tmux sway waybar foot rofi

# 4. Post-install
./post-install.sh
```

## 🎯 Key Bindings

### Sway Window Manager

**Note:** Using **Alt** as the modifier key (optimized for uConsole's compact keyboard)

**Why Alt instead of Super/Windows key?**
- ✓ More accessible on compact keyboards
- ✓ Better ergonomics on uConsole's layout
- ✓ Fewer conflicts than Ctrl
- ✓ Super/Fn keys often hardware-intercepted
- ✓ Common in i3/Sway community

| Key Binding | Action |
|------------|--------|
| `Alt + Return` | Open terminal |
| `Alt + d` | Launch rofi |
| `Alt + Shift + q` | Close window |
| `Alt + [1-9]` | Switch workspace |
| `Alt + Shift + [1-9]` | Move window to workspace |
| `Alt + h/j/k/l` | Focus window (vim-style) |
| `Alt + Shift + h/j/k/l` | Move window |
| `Alt + f` | Fullscreen |
| `Alt + Shift + Space` | Toggle floating |
| `Alt + r` | Resize mode |
| `Alt + Shift + c` | Reload config |
| `Alt + Shift + e` | Exit Sway |
| `Alt + Escape` | Lock screen |
| `Alt + p` | Screenshot (selection) |
| `Alt + Shift + p` | Screenshot (full) |

### SDR Quick Launch

| Key Binding | Action |
|------------|--------|
| `Alt + s` | Launch SDR++ |
| `Alt + a` | ADS-B monitor |
| `Alt + Shift + a` | AIS monitor |

### Tmux

| Key Binding | Action |
|------------|--------|
| `Ctrl + a` | Prefix key |
| `Prefix + \|` | Split vertical |
| `Prefix + -` | Split horizontal |
| `Prefix + h/j/k/l` | Navigate panes |
| `Prefix + H/J/K/L` | Resize panes |
| `Prefix + r` | Reload config |
| `Prefix + I` | Install plugins |

### Neovim

| Key Binding | Action |
|------------|--------|
| `Space` | Leader key |
| `Leader + e` | Toggle file tree |
| `Leader + ff` | Find files |
| `Leader + fg` | Live grep |
| `Leader + w` | Save |
| `Leader + q` | Quit |
| `gd` | Go to definition |
| `K` | Hover docs |

## 🛰️ SDR Commands

### Quick Launch Aliases

```bash
sdr              # Launch SDR++
adsb             # Monitor aircraft (1090 MHz)
ais              # Monitor ships (161.975/162.025 MHz)
weather          # Weather satellite receiver
rtl-calibrate    # Calibrate PPM offset
```

### Frequency Presets

```bash
freq-adsb        # ADS-B (1090 MHz)
freq-noaa        # NOAA satellites (137.1 MHz)
freq-ais         # AIS (161.975 MHz)
freq-weather     # Weather radio (162.4 MHz)
```

### Common Frequencies

- **ADS-B (Aircraft)**: 1090 MHz
- **NOAA Weather Satellites**: 137.1, 137.62, 137.9125 MHz
- **AIS (Ships)**: 161.975, 162.025 MHz
- **Weather Radio**: 162.400-162.550 MHz
- **FM Radio**: 88-108 MHz
- **Air Band**: 118-137 MHz
- **ISS**: 145.8 MHz

## 📁 Directory Structure

```
uconsole-dotfiles/
├── bash/              # Bash configuration
│   └── .bashrc
├── nvim/              # Neovim configuration
│   └── .config/nvim/init.lua
├── tmux/              # Tmux configuration
│   └── .config/tmux/tmux.conf
├── sway/              # Sway window manager
│   └── .config/sway/config
├── waybar/            # Status bar
│   └── .config/waybar/
├── foot/              # Terminal emulator
│   └── .config/foot/foot.ini
├── rofi/              # Application launcher
│   └── .config/rofi/config.rasi
├── setup.sh           # Main installation script
├── build-from-source.sh  # Build SDR tools
├── post-install.sh    # Post-install configuration
├── packages.txt       # APT packages list
└── README.md          # This file
```

## 🎨 Customization

### Changing Theme

All color schemes use Gruvbox Dark. To change:

1. **Sway**: Edit colors in `~/.config/sway/config`
2. **Waybar**: Edit CSS in `~/.config/waybar/style.css`
3. **Foot**: Edit colors in `~/.config/foot/foot.ini`
4. **Neovim**: Change colorscheme in `~/.config/nvim/init.lua`

### Adding Keybindings

**For Sway**: Edit `~/.config/sway/config`
**For Bash aliases**: Edit `~/.bashrc`

### Installing Additional Packages

Add to `packages.txt` and re-run `setup.sh`, or install manually:

```bash
sudo apt install package-name
```

## 🔧 Troubleshooting

### RTL-SDR Not Detected

```bash
# Test dongle
rtl_test

# Check USB permissions
lsusb
# Should see Realtek device

# Reload udev rules
sudo udevadm control --reload-rules
sudo udevadm trigger
```

### Sway Won't Start

```bash
# Check logs
journalctl -xe

# Try from TTY (Ctrl+Alt+F2)
sway

# Check if Wayland is available
echo $XDG_SESSION_TYPE
```

### Neovim Plugins Not Installing

```bash
# Launch nvim and run
:Lazy sync

# Check for errors
:checkhealth
```

### Waybar Not Showing

```bash
# Restart waybar
killall waybar
waybar &

# Check config syntax
waybar -c ~/.config/waybar/config
```

## 📚 Resources

### Documentation
- [Sway Documentation](https://github.com/swaywm/sway/wiki)
- [Neovim Documentation](https://neovim.io/doc/)
- [RTL-SDR Blog](https://www.rtl-sdr.com)
- [Signal Identification Wiki](https://www.sigidwiki.com)

### Communities
- [r/swaywm](https://reddit.com/r/swaywm)
- [r/neovim](https://reddit.com/r/neovim)
- [r/rtlsdr](https://reddit.com/r/rtlsdr)
- [r/cyberDeck](https://reddit.com/r/cyberDeck)

## 🤝 Contributing

Feel free to submit issues and pull requests!

## 📝 License

MIT License - See LICENSE file for details

## 🔒 Security & Privacy

**Important:** This repository includes a comprehensive `.gitignore` to protect sensitive data. See **[SECURITY.md](SECURITY.md)** for:
- What's automatically protected
- How to safely share your dotfiles
- Preventing credential leaks
- SDR privacy considerations
- Emergency procedures if you commit something sensitive

**Always review** what you're committing before pushing to public repositories!

## 🙏 Credits

- **Gruvbox** theme by morhetz
- **Sway** by Drew DeVault and contributors
- **Neovim** community
- **RTL-SDR** community
- **uConsole** by Clockwork

## ⚡ Quick Tips

1. **First Time Setup**: After installation, launch `nvim` once to install all plugins
2. **Tmux Plugins**: Press `Ctrl+a` then `I` to install tmux plugins
3. **Battery Life**: Sway is configured for aggressive power saving
4. **Screen Size**: All configs optimized for uConsole's display
5. **SDR Calibration**: Run `rtl-calibrate` to determine your dongle's PPM offset

Enjoy your cyberdeck setup! 🛰️✨
