#!/bin/bash
# PicoClaw Automated Setup Script for LicheeRV Nano
# Usage: ./setup.sh --token TELEGRAM_BOT_TOKEN --user-id TELEGRAM_USER_ID

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
TELEGRAM_TOKEN=""
TELEGRAM_USER_ID=""
GATEWAY_PORT=18790
ENABLE_TELEGRAM=true
ENABLE_WEBUI=false
LLM_PROVIDER="kilo-free"

# Function to print colored output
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

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to detect architecture
detect_arch() {
    local arch
    arch=$(uname -m)
    case $arch in
        riscv64)
            echo "riscv64"
            ;;
        aarch64|arm64)
            echo "arm64"
            ;;
        armv7l|armhf)
            echo "arm"
            ;;
        x86_64|amd64)
            echo "amd64"
            ;;
        *)
            echo "$arch"
            ;;
    esac
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --token)
            TELEGRAM_TOKEN="$2"
            shift 2
            ;;
        --user-id)
            TELEGRAM_USER_ID="$2"
            shift 2
            ;;
        --port)
            GATEWAY_PORT="$2"
            shift 2
            ;;
        --no-telegram)
            ENABLE_TELEGRAM=false
            shift
            ;;
        --webui)
            ENABLE_WEBUI=true
            shift
            ;;
        --provider)
            LLM_PROVIDER="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 [OPTIONS]"
            echo "Options:"
            echo "  --token TOKEN        Telegram bot token"
            echo "  --user-id ID         Telegram user ID"
            echo "  --port PORT          Gateway port (default: 18790)"
            echo "  --no-telegram        Disable Telegram integration"
            echo "  --webui              Enable WebUI Launcher (requires build)"
            echo "  --provider PROVIDER  LLM provider (default: kilo-free)"
            echo "  -h, --help           Show this help"
            exit 0
            ;;
        *)
            print_error "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Main setup function
main() {
    print_info "Starting PicoClaw setup for LicheeRV Nano..."
    echo "=========================================="
    
    # Check if running as root
    if [[ $EUID -ne 0 ]]; then
        print_error "This script must be run as root (use sudo)"
        exit 1
    fi
    
    # Step 1: System update
    print_info "Updating system packages..."
    apt update && apt upgrade -y
    apt install -y curl wget git htop net-tools
    print_status "System updated"
    
    # Step 2: Detect architecture and download PicoClaw
    print_info "Detecting architecture..."
    ARCH=$(detect_arch)
    if [[ "$ARCH" != "riscv64" ]]; then
        print_warning "Architecture is $ARCH, expected riscv64. Continuing anyway..."
    fi
    
    print_info "Downloading PicoClaw for $ARCH..."
    cd /tmp
    
    # Clean up any previous downloads
    rm -f picoclaw_Linux_*.tar.gz
    
    # Download latest release
    if ! curl -L -o picoclaw_Linux_${ARCH}.tar.gz \
        "https://github.com/sipeed/picoclaw/releases/latest/download/picoclaw_Linux_${ARCH}.tar.gz"; then
        print_error "Failed to download PicoClaw. Check network connection."
        exit 1
    fi
    
    print_info "Extracting PicoClaw..."
    tar -axf picoclaw_Linux_${ARCH}.tar.gz
    
    if [[ ! -f "picoclaw" ]]; then
        print_error "picoclaw binary not found in archive"
        exit 1
    fi
    
    print_info "Installing PicoClaw..."
    chmod +x picoclaw
    mv picoclaw /usr/local/bin/
    
    # Verify installation
    if ! /usr/local/bin/picoclaw version >/dev/null 2>&1; then
        print_error "PicoClaw installation failed"
        exit 1
    fi
    
    print_status "PicoClaw installed successfully"
    
    # Step 3: Initialize configuration
    print_info "Initializing PicoClaw configuration..."
    /usr/local/bin/picoclaw onboard
    
    # Step 4: Update configuration
    print_info "Updating configuration..."
    
    # Create Python script to update config
    cat > /tmp/update_config.py << 'EOF'
import json
import sys

def update_config(config_path, telegram_token="", telegram_user_id="", gateway_port=18790):
    try:
        with open(config_path, 'r') as f:
            config = json.load(f)
    except FileNotFoundError:
        print(f"Config file not found: {config_path}")
        return False
    
    # Update Telegram settings if token provided
    if telegram_token:
        telegram = config.get('channels', {}).get('telegram', {})
        telegram['enabled'] = True
        telegram['token'] = telegram_token
        if telegram_user_id:
            telegram['allow_from'] = [int(telegram_user_id)]
        config['channels']['telegram'] = telegram
        print(f"Telegram configured with token: {telegram_token[:10]}...")
    
    # Update gateway port
    gateway = config.get('gateway', {})
    gateway['host'] = '0.0.0.0'  # Allow external access
    gateway['port'] = gateway_port
    config['gateway'] = gateway
    
    # Set model provider
    agents_defaults = config.get('agents', {}).get('defaults', {})
    agents_defaults['model_name'] = 'kilo-free'  # Default provider
    
    # Save config
    with open(config_path, 'w') as f:
        json.dump(config, f, indent=2, ensure_ascii=False)
    
    print(f"Configuration updated successfully")
    print(f"  Gateway host: {gateway['host']}")
    print(f"  Gateway port: {gateway['port']}")
    if telegram_token:
        print(f"  Telegram: enabled")
        if telegram_user_id:
            print(f"  Allowed user: {telegram_user_id}")
    return True

if __name__ == "__main__":
    import sys
    if len(sys.argv) < 4:
        print("Usage: python3 update_config.py <config_path> <token> <user_id> <port>")
        sys.exit(1)
    
    config_path = sys.argv[1]
    token = sys.argv[2]
    user_id = sys.argv[3]
    port = int(sys.argv[4]) if len(sys.argv) > 4 else 18790
    
    success = update_config(config_path, token, user_id, port)
    sys.exit(0 if success else 1)
EOF
    
    # Run config update
    if ! python3 /tmp/update_config.py \
        "/root/.picoclaw/config.json" \
        "$TELEGRAM_TOKEN" \
        "$TELEGRAM_USER_ID" \
        "$GATEWAY_PORT"; then
        print_error "Failed to update configuration"
        exit 1
    fi
    
    rm -f /tmp/update_config.py
    
    # Step 5: Create systemd service
    print_info "Creating systemd service..."
    cat > /etc/systemd/system/picoclaw.service << EOF
[Unit]
Description=PicoClaw AI Assistant Gateway
After=network.target
Wants=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root
ExecStart=/usr/local/bin/picoclaw gateway
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF
    
    # Step 6: Enable and start service
    print_info "Enabling and starting PicoClaw service..."
    systemctl daemon-reload
    systemctl enable picoclaw.service
    systemctl start picoclaw.service
    
    # Wait a moment for service to start
    sleep 3
    
    # Step 7: Check service status
    if systemctl is-active --quiet picoclaw.service; then
        print_status "PicoClaw service is running"
    else
        print_error "PicoClaw service failed to start"
        print_info "Check logs with: journalctl -u picoclaw.service -n 20"
        exit 1
    fi
    
    # Step 8: Create backup script
    print_info "Creating backup script..."
    cat > /usr/local/bin/backup-picoclaw.sh << 'EOF'
#!/bin/bash
# PicoClaw Backup Script
BACKUP_DIR="/root/backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/picoclaw-backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"
tar -czf "$BACKUP_FILE" /root/.picoclaw /etc/systemd/system/picoclaw.service 2>/dev/null

if [[ $? -eq 0 ]]; then
    echo "Backup created: $BACKUP_FILE"
    echo "Size: $(du -h "$BACKUP_FILE" | cut -f1)"
else
    echo "Backup failed"
    exit 1
fi
EOF
    chmod +x /usr/local/bin/backup-picoclaw.sh
    
    # Step 9: Create update script
    cat > /usr/local/bin/update-picoclaw.sh << 'EOF'
#!/bin/bash
# PicoClaw Update Script
set -e

echo "Stopping PicoClaw service..."
systemctl stop picoclaw.service

echo "Downloading latest version..."
ARCH=$(uname -m)
cd /tmp
curl -L -o picoclaw_Linux_$ARCH.tar.gz \
    https://github.com/sipeed/picoclaw/releases/latest/download/picoclaw_Linux_$ARCH.tar.gz

echo "Extracting..."
tar -axf picoclaw_Linux_$ARCH.tar.gz
chmod +x picoclaw
mv picoclaw /usr/local/bin/

echo "Restarting service..."
systemctl start picoclaw.service

echo "PicoClaw updated successfully!"
picoclaw version
EOF
    chmod +x /usr/local/bin/update-picoclaw.sh
    
    # Final status
    echo "=========================================="
    print_status "PicoClaw setup completed successfully!"
    echo ""
    print_info "Service information:"
    echo "  Status: systemctl status picoclaw.service"
    echo "  Logs: journalctl -u picoclaw.service -f"
    echo "  Restart: systemctl restart picoclaw.service"
    echo ""
    print_info "Useful commands:"
    echo "  Chat via CLI: /usr/local/bin/picoclaw agent"
    echo "  Backup: /usr/local/bin/backup-picoclaw.sh"
    echo "  Update: /usr/local/bin/update-picoclaw.sh"
    echo ""
    print_info "Telegram bot:"
    if [[ -n "$TELEGRAM_TOKEN" ]]; then
        echo "  Token: ${TELEGRAM_TOKEN:0:10}..."
        echo "  Send a message to your bot to test!"
    else
        echo "  Not configured (use --token and --user-id flags)"
    fi
    echo ""
    print_info "Gateway accessible at:"
    echo "  http://$(hostname -I | awk '{print $1}'):$GATEWAY_PORT"
    echo ""
    print_warning "IMPORTANT: Change root password with 'passwd root'"
    print_warning "IMPORTANT: Backup your config: /usr/local/bin/backup-picoclaw.sh"
}

# Run main function
main "$@"