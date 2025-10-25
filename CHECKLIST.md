# Installation Checklist

Use this checklist to track your setup progress.

## Pre-Installation
- [ ] Backup any existing configs you want to keep
- [ ] Ensure you have internet connection
- [ ] Have at least 2GB free disk space
- [ ] RTL-SDR dongle available (optional, for testing)

## Main Installation
- [ ] Clone dotfiles repo: `git clone <repo-url> ~/dotfiles`
- [ ] Make scripts executable: `chmod +x ~/dotfiles/*.sh`
- [ ] Run setup script: `cd ~/dotfiles && ./setup.sh`
- [ ] Wait for all packages to install (~10-20 minutes)
- [ ] Wait for builds to complete (~30-60 minutes)

## Post-Installation
- [ ] Reboot system
- [ ] Select "Sway" at login screen
- [ ] Test terminal: Press `Super + Return`
- [ ] Test app launcher: Press `Super + d`
- [ ] Open Neovim once to install plugins: `nvim`
- [ ] Start tmux and install plugins: `tmux` then `Ctrl+a` `I`

## Configuration
- [ ] Set Git username and email (done in post-install)
- [ ] Copy SSH public key to GitHub/GitLab (if using)
- [ ] Configure WiFi (if needed)
- [ ] Test RTL-SDR: `rtl_test`
- [ ] Calibrate RTL-SDR: `rtl-calibrate` (if needed)

## Testing SDR Tools
- [ ] Launch SDR++: `sdr` or `Super + s`
- [ ] Test ADS-B: `adsb` or `Super + a` (need antenna tuned to 1090MHz)
- [ ] Test AIS: `ais` or `Super + Shift + a` (near water with antenna)
- [ ] Verify all helper scripts in `~/.local/bin/`

## Customization (Optional)
- [ ] Review and adjust Sway config: `~/.config/sway/config`
- [ ] Customize Waybar: `~/.config/waybar/`
- [ ] Add personal aliases to `~/.bashrc`
- [ ] Configure additional keybindings
- [ ] Set up additional workspaces

## Documentation
- [ ] Read README.md
- [ ] Review QUICKREF.txt
- [ ] Check SDR cheat sheet: `~/Documents/sdr/sdr-cheatsheet.md`
- [ ] Bookmark useful resources

## Troubleshooting Checklist
If something doesn't work:
- [ ] Check logs: `journalctl -xe`
- [ ] Verify package installation: `dpkg -l | grep <package>`
- [ ] Test from TTY: `Ctrl+Alt+F2`, login, run `sway`
- [ ] Check config syntax for specific tools
- [ ] Review error messages in terminal

## Common Issues

### Sway won't start
- Check Wayland support
- Try from TTY
- Review logs: `journalctl -xe`

### RTL-SDR not detected
- Run `lsusb` to verify device
- Check udev rules: `/etc/udev/rules.d/20-rtlsdr.rules`
- Try `rtl_test` to diagnose

### Waybar not showing
- Kill and restart: `killall waybar && waybar &`
- Check config: `waybar -c ~/.config/waybar/config`

### Neovim plugins not working
- Run `:Lazy sync` in Neovim
- Check health: `:checkhealth`

## Notes

Add your own notes here:

Installation date: _______________
Issues encountered: _______________
RTL-SDR PPM offset: _______________
Custom modifications: _______________
