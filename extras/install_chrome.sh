#!/bin/bash

# ============================================================
# Google Chrome Stable installer for Ubuntu
#
# Target environment: Ubuntu 26.04 or newer, AMD64
#
# Design principles:
#   - Native Ubuntu mechanisms
#   - Simplicity
#   - Transparency
#   - User control
#   - Idempotency
#   - Recoverability
#
# The script can normally be restarted from the beginning
# after an interrupted installation.
# ============================================================

# ============================================================
# STEP 0: Check existing installation
# ============================================================

echo
echo "=== Step 0: Check existing installation ==="
echo

if [[ "$(dpkg-query -W -f='${Status}' google-chrome-stable 2>/dev/null)" \
      == "install ok installed" ]]; then

    echo "Google Chrome Stable is already installed."
    google-chrome --version

    echo
    echo "To update the existing installation:"
    echo
    echo "    sudo apt-get update"
    echo "    sudo apt-get install --only-upgrade google-chrome-stable"

    echo
    echo "To completely uninstall Chrome before reinstalling:"
    echo
    echo "    sudo apt-get purge google-chrome-stable"
    echo "    sudo rm -f /etc/apt/sources.list.d/google-chrome.list"
    echo "    sudo rm -f /etc/apt/sources.list.d/google-chrome.sources"
    echo "    sudo rm -f /etc/apt/apt.conf.d/52unattended-upgrades-chrome"
    echo "    sudo apt-get autoremove --purge"
    echo "    sudo apt-get update"

    echo
    echo "Optional: Remove personal Chrome data."
    echo "WARNING: This permanently deletes local Chrome profiles,"
    echo "settings, bookmarks, browsing history and cached data."
    echo
    echo '    rm -rf "$HOME/.config/google-chrome"'
    echo '    rm -rf "$HOME/.cache/google-chrome"'

    echo
    echo "After uninstalling, run this installer again."
    echo "No system changes have been made."

    exit 0
fi

echo "No completed Google Chrome Stable installation found."
echo "Continuing with installation."


# ============================================================
# STEP 1: Verify environment
# ============================================================

echo
echo "=== Step 1: Verify environment ==="
echo
echo "This script is intended for:"
echo "  - Ubuntu 26.04 or newer (recommended)"
echo "  - AMD64 architecture"
echo "  - APT package management"
echo "  - Systemd"
echo "  - User with sudo privileges"
echo "  - Working internet connection"
echo

echo "Operating system:"
cat /etc/os-release
echo

echo "CPU architecture:"
uname -m
echo

echo "Package architecture:"
dpkg --print-architecture
echo

echo "APT version:"
apt-get --version | head -n 1
echo

echo "Init system:"
ps -p 1 -o comm=
echo

echo "Current user:"
whoami
echo

echo "User groups:"
groups
echo

echo "Available disk space:"
df -h /
echo

read -r -p "Does the environment look suitable? Continue [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi


# ============================================================
# STEP 2: Prepare system
# ============================================================

echo
echo "=== Step 2: Prepare system ==="
echo
echo "Complete any previously interrupted package installations."
echo "Repair package dependencies if necessary."
echo "Refresh APT package lists."
echo "Install required tools."
echo
echo "Required packages:"
echo "  - wget"
echo "  - ca-certificates"
echo "  - unattended-upgrades"
echo

read -r -p "Prepare system [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi

sudo dpkg --configure -a

sudo apt-get update

sudo apt-get --fix-broken install

sudo apt-get install wget ca-certificates unattended-upgrades


# ============================================================
# STEP 3: Download Chrome
# ============================================================

echo
echo "=== Step 3: Download Chrome ==="
echo
echo "Download the latest stable AMD64 package directly from Google."
echo "Reuse the same download directory on subsequent executions."
echo

WORK_DIR="$HOME/.cache/install-chrome"
CHROME_PACKAGE="$WORK_DIR/google-chrome-stable_current_amd64.deb"

mkdir -p "$WORK_DIR"

wget -O "$CHROME_PACKAGE" \
    https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

echo
echo "Downloaded package:"
ls -lh "$CHROME_PACKAGE"

echo
echo "Package information:"
dpkg-deb --info "$CHROME_PACKAGE"


# ============================================================
# STEP 4: Install Chrome
# ============================================================

echo
echo "=== Step 4: Install Chrome ==="
echo
echo "Install Chrome using APT."
echo "APT resolves and installs the required dependencies."
echo "An existing Chrome installation will be reused or upgraded."
echo "The Google package configures its own APT repository."
echo

read -r -p "Install the downloaded package [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi

sudo apt-get install "$CHROME_PACKAGE"

echo
echo "Installed Chrome version:"
google-chrome --version


# ============================================================
# STEP 5: Verify repository
# ============================================================

echo
echo "=== Step 5: Verify repository ==="
echo
echo "Chrome should now have its own APT repository."
echo "Future updates will be distributed through this repository."
echo

sudo apt-get update

echo
echo "Google Chrome repository configuration:"
cat /etc/apt/sources.list.d/google-chrome*

echo
echo "Installed and available Chrome versions:"
apt-cache policy google-chrome-stable

echo
echo "Google repository metadata:"
apt-cache policy | grep -A 3 "dl.google.com"

echo

read -r -p "Does the repository configuration look correct [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi


# ============================================================
# STEP 6: Enable automatic updates
# ============================================================

echo
echo "=== Step 6: Enable automatic updates ==="
echo
echo "Use Ubuntu's native unattended-upgrades mechanism."
echo
echo "  - Allow automatic updates from Google's stable repository."
echo "  - Enable daily APT package list updates."
echo "  - Enable daily unattended upgrades."
echo "  - Use Ubuntu's existing systemd timers."
echo
echo "Existing Ubuntu update origins will remain enabled."
echo

read -r -p "Configure automatic updates [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi

# Allow automatic updates from the Google stable repository.
# Overwrite the same configuration file on every execution.

sudo tee /etc/apt/apt.conf.d/52unattended-upgrades-chrome <<'EOF'
Unattended-Upgrade::Origins-Pattern {
    "site=dl.google.com,archive=stable,component=main";
};
EOF

# Enable daily automatic updates.
# Select Yes when prompted.

sudo dpkg-reconfigure -plow unattended-upgrades

# Enable Ubuntu's native APT systemd timers.

sudo systemctl enable --now apt-daily.timer
sudo systemctl enable --now apt-daily-upgrade.timer


# ============================================================
# STEP 7: Verify installation
# ============================================================

echo
echo "=== Step 7: Verify installation ==="

echo
echo "Installed Chrome version:"
google-chrome --version

echo
echo "Chrome package status:"
apt-cache policy google-chrome-stable

echo
echo "Automatic update configuration:"
apt-config dump APT::Periodic

echo
echo "Allowed update origins:"
apt-config dump Unattended-Upgrade::Allowed-Origins
apt-config dump Unattended-Upgrade::Origins-Pattern

echo
echo "APT systemd timers:"
systemctl list-timers 'apt-*' --all

echo
echo "Package management status:"
sudo dpkg --audit

echo
echo "Simulate automatic updates without installing anything:"
sudo unattended-upgrade --dry-run --debug

echo

read -r -p "Does the installation look correct [y/N]? " answer

if [[ "$answer" != "y" ]]; then
    exit 0
fi

# Remove temporary installation files.

echo
echo "Remove temporary installation files."

rm -f "$CHROME_PACKAGE"
rmdir "$WORK_DIR"

echo
echo "============================================================"
echo "Google Chrome installation completed."
echo
echo "Chrome is managed by Ubuntu's APT package management."
echo "Automatic updates have been configured."
echo
echo "Start Chrome:"
echo "    google-chrome"
echo
echo "Check Chrome version:"
echo "    google-chrome --version"
echo
echo "Check available Chrome updates:"
echo "    apt-cache policy google-chrome-stable"
echo
echo "The installer can be executed again if necessary."
echo "============================================================"
