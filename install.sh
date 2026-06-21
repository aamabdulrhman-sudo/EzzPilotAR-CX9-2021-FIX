#!/bin/bash

# ==========================================
#   EzzPilotAR CX9 2021 Firmware Fix
#   Repository:
#   github.com/aamabdulrhman-sudo/EzzPilotAR-CX9-2021-FIX
# ==========================================
#
# Installation URL:
# https://raw.githubusercontent.com/aamabdulrhman-sudo/EzzPilotAR-CX9-2021-FIX/cx9-2021-me-fw-fix/install.sh
#
# Comma Custom Software:
# https://github.com/aamabdulrhman-sudo/EzzPilotAR-CX9-2021-FIX
#

set -e

REPO_URL="https://github.com/aamabdulrhman-sudo/EzzPilotAR-CX9-2021-FIX.git"
BRANCH="${BRANCH:-cx9-2021-me-fw-fix}"

INSTALL_DIR="/data/openpilot"
BACKUP_DIR="/data/openpilot.bak"

GREEN='\033[0;32m'
CYAN='\033[0;36m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${CYAN}"
echo "============================================"
echo " EzzPilotAR CX9 2021 Firmware Fix Installer "
echo "============================================"
echo -e "${NC}"

# Stop openpilot if running
echo -e "${GREEN}[*] Stopping openpilot...${NC}"
pkill -f manager.py 2>/dev/null || true
sleep 2

# Backup existing installation
if [ -d "$INSTALL_DIR" ]; then
  echo -e "${GREEN}[*] Backing up existing installation...${NC}"
  rm -rf "$BACKUP_DIR"
  mv "$INSTALL_DIR" "$BACKUP_DIR"
fi

# Clone repository including submodules
echo -e "${GREEN}[*] Cloning repository...${NC}"
git clone --recurse-submodules \
  --branch "$BRANCH" \
  "$REPO_URL" \
  "$INSTALL_DIR"

cd "$INSTALL_DIR"

# Ensure submodules are synced
echo -e "${GREEN}[*] Syncing submodules...${NC}"
git submodule sync --recursive
git submodule update --init --recursive

# Build if needed
if [ ! -f prebuilt ]; then
  echo -e "${GREEN}[*] Building openpilot...${NC}"

  if [ -f "system/manager/build.py" ]; then
    cd system/manager
    ./build.py || true
    cd "$INSTALL_DIR"
  fi
fi

echo -e "${CYAN}"
echo "============================================"
echo "   Installation completed successfully"
echo "============================================"
echo -e "${NC}"

echo -e "${GREEN}[*] Rebooting device...${NC}"
sleep 3
reboot
