#!/bin/bash

# Build tools from source that aren't in apt repos
# Optimized for uConsole/ARM systems

# NOTE: Many SDR tools ARE available in repos on newer Debian/Ubuntu!
# Check first: apt search sdrpp gqrx dump1090
# 
# For faster install, you might want to:
# 1. Try: sudo apt install sdrpp gqrx-sdr dump1090-fa
# 2. Only build from source if packages aren't available
#
# This script builds from source for maximum compatibility across distros

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[BUILD]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

BUILD_DIR="$HOME/.build-temp"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# Function to check if command exists
command_exists() {
    command -v "$1" &> /dev/null
}

# 1. SDR++ (Modern SDR software)
log_info "Building SDR++..."
if ! command_exists sdrpp; then
    if [ ! -d "SDRPlusPlus" ]; then
        git clone https://github.com/AlexandreRouma/SDRPlusPlus.git
    fi
    cd SDRPlusPlus
    git pull
    mkdir -p build && cd build
    cmake .. \
        -DOPT_BUILD_AIRSPY_SOURCE=OFF \
        -DOPT_BUILD_AIRSPYHF_SOURCE=OFF \
        -DOPT_BUILD_BLADERF_SOURCE=OFF \
        -DOPT_BUILD_LIMESDR_SOURCE=OFF \
        -DOPT_BUILD_PERSEUS_SOURCE=OFF \
        -DOPT_BUILD_RTLSDR_SOURCE=ON \
        -DOPT_BUILD_SDRPLAY_SOURCE=OFF
    make -j$(nproc)
    sudo make install
    cd "$BUILD_DIR"
    log_info "SDR++ installed successfully"
else
    log_info "SDR++ already installed"
fi

# 2. dump1090 (ADS-B decoder)
log_info "Building dump1090..."
if [ ! -f "$HOME/.local/bin/dump1090" ]; then
    if [ ! -d "dump1090" ]; then
        git clone https://github.com/flightaware/dump1090.git
    fi
    cd dump1090
    git pull
    make
    mkdir -p "$HOME/.local/bin"
    cp -f dump1090 "$HOME/.local/bin/"
    cd "$BUILD_DIR"
    log_info "dump1090 installed successfully"
else
    log_info "dump1090 already installed"
fi

# 3. rtl_ais (AIS decoder)
log_info "Building rtl_ais..."
if [ ! -f "$HOME/.local/bin/rtl_ais" ]; then
    if [ ! -d "rtl-ais" ]; then
        git clone https://github.com/dgiardini/rtl-ais.git
    fi
    cd rtl-ais
    git pull
    mkdir -p build && cd build
    cmake ..
    make
    cp -f rtl_ais "$HOME/.local/bin/"
    cd "$BUILD_DIR"
    log_info "rtl_ais installed successfully"
else
    log_info "rtl_ais already installed"
fi

# 4. kalibrate-rtl (For calibrating RTL-SDR dongles)
log_info "Building kalibrate-rtl..."
if ! command_exists kal; then
    if [ ! -d "kalibrate-rtl" ]; then
        git clone https://github.com/steve-m/kalibrate-rtl.git
    fi
    cd kalibrate-rtl
    git pull
    ./bootstrap
    ./configure
    make
    sudo make install
    cd "$BUILD_DIR"
    log_info "kalibrate-rtl installed successfully"
else
    log_info "kalibrate-rtl already installed"
fi

# 5. rtl_433 (Generic data decoder for 433MHz devices)
log_info "Building rtl_433..."
if ! command_exists rtl_433; then
    if [ ! -d "rtl_433" ]; then
        git clone https://github.com/merbanan/rtl_433.git
    fi
    cd rtl_433
    git pull
    mkdir -p build && cd build
    cmake ..
    make
    sudo make install
    cd "$BUILD_DIR"
    log_info "rtl_433 installed successfully"
else
    log_info "rtl_433 already installed"
fi

# 6. SoapySDR (SDR abstraction library)
log_info "Building SoapySDR..."
if ! command_exists SoapySDRUtil; then
    if [ ! -d "SoapySDR" ]; then
        git clone https://github.com/pothosware/SoapySDR.git
    fi
    cd SoapySDR
    git pull
    mkdir -p build && cd build
    cmake ..
    make -j$(nproc)
    sudo make install
    sudo ldconfig
    cd "$BUILD_DIR"
    log_info "SoapySDR installed successfully"
else
    log_info "SoapySDR already installed"
fi

# 7. Create helper scripts
log_info "Creating helper scripts..."
mkdir -p "$HOME/.local/bin"

# ADS-B monitoring script
cat > "$HOME/.local/bin/adsb-monitor" << 'EOF'
#!/bin/bash
cd "$HOME/.build-temp/dump1090" 2>/dev/null || cd "$HOME/dump1090" 2>/dev/null || {
    echo "dump1090 directory not found"
    exit 1
}
./dump1090 --interactive --net --net-http-port 8080
EOF

# AIS monitoring script
cat > "$HOME/.local/bin/ais-monitor" << 'EOF'
#!/bin/bash
rtl_ais -n -h 127.0.0.1 -P 10110
EOF

# Weather satellite script
cat > "$HOME/.local/bin/weather-sat" << 'EOF'
#!/bin/bash
echo "Weather Satellite Receiver"
echo "Frequency: 137.1 MHz (NOAA 15)"
echo "         : 137.62 MHz (NOAA 18)"
echo "         : 137.9125 MHz (NOAA 19)"
echo ""
rtl_fm -f 137.1M -s 60k -g 45 -p 55 -E wav -E deemp -F 9 - | sox -t raw -r 60k -e signed -b 16 -c 1 -V1 - output.wav rate 11025
EOF

# RTL-SDR calibration script
cat > "$HOME/.local/bin/rtl-calibrate" << 'EOF'
#!/bin/bash
echo "Calibrating RTL-SDR..."
echo "This will scan GSM bands to determine PPM offset"
kal -s GSM900
EOF

# Make all scripts executable
chmod +x "$HOME/.local/bin/adsb-monitor"
chmod +x "$HOME/.local/bin/ais-monitor"
chmod +x "$HOME/.local/bin/weather-sat"
chmod +x "$HOME/.local/bin/rtl-calibrate"

log_info "Helper scripts created in ~/.local/bin/"

# Cleanup
log_info "Cleaning up build directory..."
cd "$HOME"
# Uncomment to remove build files:
# rm -rf "$BUILD_DIR"

log_info "Build process complete!"
log_info "All tools installed to ~/.local/bin/ and system paths"
