#!/bin/bash

# Quick SDR Tools Install - Try repos first, build only if needed
# Much faster than building from source!

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_info "Quick SDR Tools Installer"
log_info "Trying repos first, building only if needed..."
echo ""

# Make sure we have the osmocom PPA for RTL-SDR stuff
log_info "Checking for RTL-SDR repositories..."
if ! grep -q "osmocom" /etc/apt/sources.list.d/*.list 2>/dev/null; then
    log_info "Adding osmocom PPA for better RTL-SDR package availability..."
    sudo add-apt-repository -y ppa:osmocom/rtl-sdr || log_warn "Could not add PPA"
    sudo apt update
else
    log_info "RTL-SDR repos already configured"
fi

# Try to install from repos first
log_info "Attempting to install from repositories..."

# SDR++ (may be in newer repos)
if apt-cache show sdrpp &>/dev/null; then
    log_info "Found sdrpp in repos, installing..."
    sudo apt install -y sdrpp
else
    log_warn "sdrpp not in repos, will need to build from source"
    BUILD_SDRPP=true
fi

# dump1090 (often available as dump1090-fa or dump1090-mutability)
if apt-cache show dump1090-fa &>/dev/null; then
    log_info "Found dump1090-fa in repos, installing..."
    sudo apt install -y dump1090-fa
    DUMP1090_INSTALLED=true
elif apt-cache show dump1090-mutability &>/dev/null; then
    log_info "Found dump1090-mutability in repos, installing..."
    sudo apt install -y dump1090-mutability
    DUMP1090_INSTALLED=true
else
    log_warn "dump1090 not in repos, will need to build from source"
    BUILD_DUMP1090=true
fi

# GQRX (usually available)
if apt-cache show gqrx-sdr &>/dev/null; then
    log_info "Found gqrx in repos, installing..."
    sudo apt install -y gqrx-sdr
else
    log_warn "gqrx not in repos"
fi

# multimon-ng (usually available)
if apt-cache show multimon-ng &>/dev/null; then
    log_info "Found multimon-ng in repos, installing..."
    sudo apt install -y multimon-ng
fi

# rtl_433 (sometimes available)
if apt-cache show rtl-433 &>/dev/null; then
    log_info "Found rtl_433 in repos, installing..."
    sudo apt install -y rtl-433
    RTL433_INSTALLED=true
else
    log_warn "rtl_433 not in repos, will need to build from source"
    BUILD_RTL433=true
fi

echo ""
log_info "Repository installation complete!"
echo ""

# If we need to build anything, do it now
if [ "$BUILD_SDRPP" = true ] || [ "$BUILD_DUMP1090" = true ] || [ "$BUILD_RTL433" = true ]; then
    log_warn "Some tools need to be built from source..."
    log_warn "This will take 30-60 minutes on ARM CPU"
    read -p "Continue with building from source? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        # Run the full build script
        bash "$(dirname "$0")/build-from-source.sh"
    else
        log_info "Skipping source builds. You can run build-from-source.sh later."
    fi
else
    log_info "All tools installed from repos! No building needed. 🎉"
fi

# Create helper scripts regardless
log_info "Creating helper scripts..."
mkdir -p "$HOME/.local/bin"

# ADS-B script
if [ "$DUMP1090_INSTALLED" = true ]; then
    cat > "$HOME/.local/bin/adsb-monitor" << 'ADSB_EOF'
#!/bin/bash
# Use installed version
dump1090-fa --interactive --net --net-http-port 8080
ADSB_EOF
else
    cat > "$HOME/.local/bin/adsb-monitor" << 'ADSB_EOF'
#!/bin/bash
# Use built version
cd "$HOME/.build-temp/dump1090" 2>/dev/null || {
    echo "dump1090 not found. Install it or build from source."
    exit 1
}
./dump1090 --interactive --net --net-http-port 8080
ADSB_EOF
fi

# Other helper scripts
cat > "$HOME/.local/bin/rtl-scan" << 'SCAN_EOF'
#!/bin/bash
echo "Scanning common frequencies..."
rtl_power -f 88M:108M:100k -i 1 -g 40 fm_scan.csv
echo "Results saved to fm_scan.csv"
SCAN_EOF

cat > "$HOME/.local/bin/rtl-calibrate" << 'CAL_EOF'
#!/bin/bash
echo "Calibrating RTL-SDR PPM offset..."
echo "Make sure you're near a GSM tower"
kal -s GSM900
CAL_EOF

chmod +x "$HOME/.local/bin/adsb-monitor"
chmod +x "$HOME/.local/bin/rtl-scan"
chmod +x "$HOME/.local/bin/rtl-calibrate"

log_info "Helper scripts created in ~/.local/bin/"
echo ""
log_info "Quick install complete!"
echo ""
log_info "Installed from repos (fast):"
[ "$DUMP1090_INSTALLED" = true ] && echo "  ✓ dump1090"
[ "$RTL433_INSTALLED" = true ] && echo "  ✓ rtl_433"
command -v gqrx &>/dev/null && echo "  ✓ gqrx"
command -v multimon-ng &>/dev/null && echo "  ✓ multimon-ng"
echo ""
log_info "Available commands:"
echo "  sdr               (if sdrpp installed)"
echo "  gqrx              (if installed)"
echo "  adsb-monitor      (ADS-B tracking)"
echo "  rtl_433           (433MHz decoder)"
echo "  rtl-scan          (frequency scanner)"
echo "  rtl-calibrate     (PPM calibration)"
