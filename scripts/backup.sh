#!/bin/bash
# PicoClaw Backup Script
# Creates backup of configuration and service files

set -e

BACKUP_DIR="/root/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/picoclaw-backup-$TIMESTAMP.tar.gz"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check if running as root
if [[ $EUID -ne 0 ]]; then
    print_error "This script must be run as root"
    exit 1
fi

# Create backup directory
mkdir -p "$BACKUP_DIR"

print_status "Creating backup of PicoClaw configuration..."

# Create backup
tar -czf "$BACKUP_FILE" \
    /root/.picoclaw \
    /etc/systemd/system/picoclaw.service \
    /usr/local/bin/picoclaw \
    2>/dev/null || true

if [[ $? -eq 0 ]]; then
    BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
    print_status "Backup created successfully!"
    echo "  File: $BACKUP_FILE"
    echo "  Size: $BACKUP_SIZE"
    
    # List contents
    echo ""
    echo "Backup contents:"
    tar -tzf "$BACKUP_FILE" | head -20
    if [[ $(tar -tzf "$BACKUP_FILE" | wc -l) -gt 20 ]]; then
        echo "... and $(($(tar -tzf "$BACKUP_FILE" | wc -l) - 20)) more files"
    fi
    
    # Cleanup old backups (keep last 5)
    echo ""
    echo "Cleaning up old backups..."
    cd "$BACKUP_DIR"
    ls -t picoclaw-backup-*.tar.gz | tail -n +6 | xargs -r rm
    print_status "Kept last 5 backups"
    
else
    print_error "Backup failed"
    exit 1
fi