#!/bin/bash
#
# This script installs all packages listed in 'packages.lst' using paru.
# It will first check if paru is installed and install it from the AUR if not.
#

set -e # Exit immediately if a command fails

# --- Configuration ---
PACKAGE_FILE="packages.lst"

# --- Check 1: Ensure package file exists ---
if [ ! -f "$PACKAGE_FILE" ]; then
    echo "Error: Package file '$PACKAGE_FILE' not found."
    echo "Please make sure it's in the same directory as this script."
    exit 1
fi

# --- Check 2: Check for paru and install if missing ---
if ! command -v paru &> /dev/null; then
    echo "-> 'paru' not found. Installing paru from the AUR..."
    
    # 1. Install dependencies to build packages
    sudo pacman -S --needed base-devel git --noconfirm
    
    # 2. Use a temporary directory for a clean build
    SCRIPT_DIR=$(pwd)
    TMP_DIR=$(mktemp -d)
    
    echo "-> Cloning 'paru' into temporary directory: $TMP_DIR"
    cd "$TMP_DIR"
    
    # 3. Clone, build, and install
    git clone https://aur.archlinux.org/paru.git
    cd paru
    makepkg -si --noconfirm
    
    # 4. Clean up
    echo "-> Cleaning up build files..."
    cd "$SCRIPT_DIR"
    rm -rf "$TMP_DIR"
    
    echo "-> 'paru' installation complete."
else
    echo "-> 'paru' is already installed. Proceeding..."
fi

# --- Main Installation ---
echo "-> Reading packages from '$PACKAGE_FILE' and starting installation..."

# This command chain does the following:
# 1. grep -vE '^#|^$': Removes all lines starting with '#' and all empty lines.
# 2. awk '{print $1}': Takes only the first column (the package name) from the remaining lines.
# 3. sed 's/|.*//': Removes the '|' and anything after it (to fix lines like 'python-requests|wttrbar').
# 4. xargs: Passes the resulting clean list of packages as arguments to paru.
#
# paru -S --needed: Installs all packages, skipping any that are already up-to-date.
#grep -vE '^#|^$' "$PACKAGE_FILE" | awk '{print $1}' | sed 's/|.*//' | xargs paru -S --needed
grep -vE '^#|^$' "$PACKAGE_FILE" | awk '{print $1}' | sed 's/|.*//'

echo ""
echo "-> Package installation complete! 🎉"
