#!/bin/bash

# Exit immediately if a command fails
set -euo pipefail

############################################
# Logging
############################################

LOG_FILE="/tmp/setup-$(date +%Y%m%d-%H%M%S).log"

log() {
    echo "[$(date '+%H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log "Starting server setup..."

############################################
# Update System
############################################

log "Updating package lists..."

sudo apt update -y

sudo apt upgrade -y

log "Packages updated."

############################################
# Install Packages
############################################

PACKAGES="git curl vim htop wget unzip net-tools"

log "Installing packages: $PACKAGES"

sudo apt install -y $PACKAGES

log "Packages installed."

############################################
# Create User
############################################

NEW_USER="devopsuser"

if id "$NEW_USER" &>/dev/null
then
    log "User $NEW_USER already exists. Skipping."
else
    sudo useradd -m -s /bin/bash "$NEW_USER"
    sudo usermod -aG sudo "$NEW_USER"
    log "Created user $NEW_USER"
fi

############################################
# Configure Timezone
############################################

sudo timedatectl set-timezone Africa/Lagos

log "Timezone set."

############################################
# Configure Firewall
############################################

sudo ufw default deny incoming

sudo ufw default allow outgoing

sudo ufw allow ssh

sudo ufw --force enable

log "Firewall configured."

############################################
# Summary
############################################

log "Setup complete."

log "Log saved at $LOG_FILE"

echo ""

echo "===================================="

echo "SERVER SETUP SUMMARY"

echo "===================================="

echo "OS: $(lsb_release -d | cut -f2)"

echo "Created User: $NEW_USER"

echo "Timezone: Africa/Lagos"

echo "Firewall: Active"

echo "Log File: $LOG_FILE"

echo "===================================="
