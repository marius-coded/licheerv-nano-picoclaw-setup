#!/bin/bash
# PicoClaw Update Script
# Updates PicoClaw to latest version

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_info() {
    echo -e "${BLUE}[i]${NC} $1"
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
    print_error "This script must be run as root"
    exit 1
fi

# Detect architecture
detect_arch() {
    local arch
    arch=$(uname -m)
    case $arch in
        riscv64) echo "riscv64" ;;
        aarch64|arm64) echo "arm64" ;;
        armv7l|armhf) echo "arm" ;;
        x86_64|amd64) echo "amd64" ;;
        *) echo "$arch" ;;
    esac
}

ARCH=$(detect_arch)
print_info "Detected architecture: $ARCH"

# Get current version
CURRENT_VERSION=$(/usr/local/bin/picoclaw version 2>/dev/null | grep -oP 'v[\d.]+' || echo "unknown")
print_info "Current version: $CURRENT_VERSION"

# Check if update is available
print_info "Checking for updates..."
LATEST_VERSION=$(curl -s https://api.github.com/repos/sipeed/picoclaw/releases/latest | grep '"tag_name"' | cut -d'"' -f4)

if [[ "$LATEST_VERSION" == "$CURRENT_VERSION" ]]; then
    print_status "Already up to date ($CURRENT_VERSION)"
    exit 0
fi

print_info "New version available: $LATEST_VERSION"

# Create backup first
print_info "Creating backup before update..."
/usr/local/bin/backup-picoclaw.sh || print_warning "Backup failed, continuing anyway..."

# Stop service
print_info "Stopping PicoClaw service..."
systemctl stop picoclaw.service

# Download and install new version
print_info "Downloading PicoClaw $LATEST_VERSION for $ARCH..."
cd /tmp
curl -L -o picoclaw_Linux_${ARCH}.tar.gz \
    "https://github.com/sipeed/picoclaw/releases/latest/download/picoclaw_Linux_${ARCH}.tar.gz"

print_info "Extracting..."
tar -axf picoclaw_Linux_${ARCH}.tar.gz

if [[ ! -f "picoclaw" ]]; then
    print_error "picoclaw binary not found in archive"
    exit 1
fi

print_info "Installing new version..."
chmod +x picoclaw
mv picoclaw /usr/local/bin/

# Verify installation
if ! /usr/local/bin/picoclaw version >/dev/null 2>&1; then
    print_error "PicoClaw installation failed"
    exit 1
fi

NEW_VERSION=$(/usr/local/bin/picoclaw version | grep -oP 'v[\d.]+')
print_status "Installed version: $NEW_VERSION"

# Restart service
print_info "Restarting PicoClaw service..."
systemctl start picoclaw.service

# Wait for service to start
sleep 3

if systemctl is-active --quiet picoclaw.service; then
    print_status "PicoClaw service is running"
else
    print_error "PicoClaw service failed to start"
    print_info "Check logs with: journalctl -u picoclaw.service -n 20"
    exit 1
fi

# Cleanup
rm -f /tmp/picoclaw_Linux_${ARCH}.tar.gz

print_status "Update completed successfully!"
print_info "Previous version: $CURRENT_VERSION"
print_info "New version: $NEW_VERSION"
print_info "Service status: systemctl status picoclaw.service"