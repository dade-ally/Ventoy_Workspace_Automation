#!/bin/bash
set -e

# Master Persistent Environment Comprehensive Optimization Suite
# Automates: APT Repository Cache, Chrome Configurations, System Cleanups, and Monitoring Tools

echo "=========================================================="
echo "⚡ RUNNING COMPREHENSIVE PERSISTENT WORKSPACE OPTIMIZER ⚡"
echo "=========================================================="

# Get the true active username profile dynamically
CURRENT_USER=$(whoami)

# --- SECTION 1: PERSISTENT LOCAL APT REPOSITORY CACHE ---
echo "⏳ Step 1: Configuring persistent local repository cache paths..."
# Remove live-system automatic package cleanup rules
sudo rm -f /etc/apt/apt.conf.d/01clean /etc/apt/apt.conf.d/01autoclean 2>/dev/null || true

# Enforce permanent storage rules for downloaded .deb archives
sudo tee /etc/apt/apt.conf.d/99persistent-cache > /dev/null << 'EOF'
Binary::apt::APT::Keep-Downloaded-Packages "true";
APT::Keep-Downloaded-Packages "true";
EOF


# --- SECTION 2: OPTIMIZED PERSISTENT GOOGLE CHROME ---
echo "⏳ Step 2: Optimizing persistent Google Chrome launcher parameters..."
# Build the dedicated configuration profiles folder paths
mkdir -p ~/.config/google-chrome-persistent

# Check if the global Google Chrome system shortcut launcher layout exists
CHROME_DESKTOP="/usr/share/applications/google-chrome.desktop"
if [ -f "$CHROME_DESKTOP" ]; then
    # Force modify the default execution paths to include sandbox overrides and persistent directory loops
    sudo sed -i "s|Exec=/usr/bin/google-chrome-stable|Exec=/usr/bin/google-chrome-stable --no-sandbox --user-data-dir=/home/${CURRENT_USER}/.config/google-chrome-persistent|g" "$CHROME_DESKTOP"
    echo "✅ Successfully injected --no-sandbox and profile path updates into system launcher files."
else
    echo "⚠️ Warning: google-chrome.desktop launcher file not found. Skipping shortcut mapping..."
fi


# --- SECTION 3: AUTOMATED STORAGE MONITORING TOOL ---
echo "⏳ Step 3: Generating automated 'check-space' utility script..."
mkdir -p ~/.local/bin

tee ~/.local/bin/check-space > /dev/null << 'EOF'
#!/bin/bash
echo "==============================================="
echo "📊 CURRENT PERSISTENT STORAGE CONTAINER HEALTH 📊"
echo "==============================================="
df -h / | awk 'NR==1 {next} {print "Total Space Allocated : " $2 "\nUsed Workspace space  : " $3 "\nAvailable Free Track  : " $4 "\nPercent Utilization   : " $5}'
echo "==============================================="
EOF

chmod +x ~/.local/bin/check-space


# --- SECTION 4: PERMANENT PATH REGISTRATION ---
echo "⏳ Step 4: Configuring persistent profile path variables..."
if ! grep -q '\.local/bin' ~/.bashrc; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
    echo "✅ Path successfully appended to ~/.bashrc"
else
    echo "ℹ️ Path variable already exists in ~/.bashrc, skipping..."
fi


# --- SECTION 5: CORE MAINTENANCE & CLEANUP ---
echo "⏳ Step 5: Clearing old transient system cache logs..."
sudo apt-get autoremove -y
sudo apt-get clean

echo "=========================================================="
echo "🎉 SUCCESS! SYSTEM FULLY OPTIMIZED AND LOCKED TO CHIPS! 🎉"
echo "Please run: source ~/.bashrc to refresh your terminal paths"
echo "=========================================================="
