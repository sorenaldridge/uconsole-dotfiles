#!/bin/bash

# Fix Sway environment variables and permissions

echo "Fixing Sway environment and permissions..."

# 1. Add user to necessary groups
echo "Adding user to video, input, render groups..."
sudo usermod -aG video,input,render $USER

# 2. Create sway environment setup
cat > ~/.config/sway/env << 'ENVEOF'
# Sway environment variables

# Set XDG runtime directory if not set
if [ -z "$XDG_RUNTIME_DIR" ]; then
    export XDG_RUNTIME_DIR=/run/user/$(id -u)
fi

# Set WLR runtime directory
export WLR_RUNTIME_DIR="$XDG_RUNTIME_DIR"

# For better compatibility on some systems
export WLR_RENDERER=gles2
export WLR_NO_HARDWARE_CURSORS=1

# Enable Wayland for various apps
export MOZ_ENABLE_WAYLAND=1
export QT_QPA_PLATFORM=wayland
export SDL_VIDEODRIVER=wayland
export _JAVA_AWT_WM_NONREPARENTING=1
ENVEOF

# 3. Update bashrc to source sway env
if ! grep -q "sway/env" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# Source Sway environment" >> ~/.bashrc
    echo "[ -f ~/.config/sway/env ] && source ~/.config/sway/env" >> ~/.bashrc
fi

# 4. Create a sway launcher script
cat > ~/.local/bin/start-sway << 'STARTEOF'
#!/bin/bash

# Set runtime directories
export XDG_RUNTIME_DIR=/run/user/$(id -u)
export WLR_RUNTIME_DIR="$XDG_RUNTIME_DIR"

# GPU compatibility settings
export WLR_RENDERER=gles2
export WLR_NO_HARDWARE_CURSORS=1

# Make sure runtime dir exists
mkdir -p "$XDG_RUNTIME_DIR"
chmod 0700 "$XDG_RUNTIME_DIR"

# Start sway
exec sway
STARTEOF

chmod +x ~/.local/bin/start-sway

echo ""
echo "✓ Fixed Sway environment setup"
echo ""
echo "IMPORTANT: You need to log out and log back in for group changes to take effect!"
echo ""
echo "After logging back in, run: start-sway"
echo "OR just: sway (environment will be set automatically)"
echo ""
echo "DO NOT run with sudo! Sway must run as your user."
