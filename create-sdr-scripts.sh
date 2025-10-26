#!/bin/bash

# Create SDR helper scripts for repo-installed tools

mkdir -p "$HOME/.local/bin"

# SDR++ launcher
cat > "$HOME/.local/bin/sdr" << 'SCRIPT_EOF'
#!/bin/bash
if command -v sdrpp &>/dev/null; then
    sdrpp
elif command -v SDRPlusPlus &>/dev/null; then
    SDRPlusPlus
else
    echo "SDR++ not found. Install with: sudo apt install sdrpp"
    exit 1
fi
SCRIPT_EOF

# ADS-B monitor (uses dump1090-fa from repos)
cat > "$HOME/.local/bin/adsb" << 'SCRIPT_EOF'
#!/bin/bash
echo "Starting ADS-B monitoring..."
echo "Web interface: http://localhost:8080"
dump1090-fa --interactive --net --net-http-port 8080
SCRIPT_EOF

# AIS monitor (simple rtl_ais wrapper)
cat > "$HOME/.local/bin/ais" << 'SCRIPT_EOF'
#!/bin/bash
echo "Starting AIS monitoring..."
if ! command -v rtl_ais &>/dev/null; then
    echo "rtl_ais not found. Installing via pip..."
    pip3 install --user pyrtlsdr
fi
rtl_ais -n
SCRIPT_EOF

# Weather satellite receiver
cat > "$HOME/.local/bin/weather" << 'SCRIPT_EOF'
#!/bin/bash
echo "NOAA Weather Satellite Decoder"
echo "Usage: rtl_fm -f 137.5M -s 60k - | multimon-ng -t raw -a NOAA /dev/stdin"
SCRIPT_EOF

# 433MHz decoder
cat > "$HOME/.local/bin/decode433" << 'SCRIPT_EOF'
#!/bin/bash
echo "Starting 433MHz decoder..."
if command -v rtl_433 &>/dev/null; then
    rtl_433
else
    echo "rtl_433 not found. Install with: sudo apt install rtl-433"
fi
SCRIPT_EOF

# Frequency scanner
cat > "$HOME/.local/bin/scan" << 'SCRIPT_EOF'
#!/bin/bash
echo "Scanning FM band..."
rtl_power -f 88M:108M:100k -i 1 -g 40 fm_scan.csv
echo "Results saved to fm_scan.csv"
SCRIPT_EOF

# Make all executable
chmod +x "$HOME/.local/bin/sdr"
chmod +x "$HOME/.local/bin/adsb"
chmod +x "$HOME/.local/bin/ais"
chmod +x "$HOME/.local/bin/weather"
chmod +x "$HOME/.local/bin/decode433"
chmod +x "$HOME/.local/bin/scan"

echo "✓ SDR helper scripts created in ~/.local/bin/"
