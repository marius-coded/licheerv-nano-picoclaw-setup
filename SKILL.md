---
name: "LicheeRV Nano PicoClaw Setup"
description: "Complete setup guide for LicheeRV Nano (RISC-V) with PicoClaw AI assistant. Covers OS installation, SSH configuration, PicoClaw deployment, Telegram bot integration, and systemd service setup. Use when setting up a new LicheeRV Nano board or deploying PicoClaw on RISC-V hardware."
---

# LicheeRV Nano PicoClaw Setup

## What This Skill Does
Provides a complete, step-by-step guide to set up a LicheeRV Nano (RISC-V) single-board computer from scratch, install PicoClaw AI assistant, configure Telegram bot integration, and create a production-ready systemd service. Includes automated setup scripts for rapid deployment.

## Prerequisites
- LicheeRV Nano board (E or W edition)
- MicroSD card (≥8GB, recommended 16GB+)
- USB-C power supply (5V/2A)
- Ethernet cable or WiFi connection
- Another computer with SD card reader
- SSH client (Terminal on macOS/Linux, PuTTY on Windows)
- Telegram account and bot token (from @BotFather)

## Quick Start

### 1. Flash OS (on your computer)
Download and flash the latest LicheeRV Nano OS image to SD card.

### 2. Boot and SSH (first time)
```bash
# Find board IP (check router or use nmap)
ssh root@<board-ip>  # Default password: root
```

### 3. Run Automated Setup
```bash
# Download and run the setup script
wget -O - https://raw.githubusercontent.com/your-repo/licheerv-setup/main/setup.sh | bash
```

### 4. Configure PicoClaw
```bash
# Edit config with your Telegram bot token
nano /root/.picoclaw/config.json
```

### 5. Start Services
```bash
systemctl start picoclaw
# Test: send message to your Telegram bot
```

---

## Step-by-Step Guide

### Phase 1: OS Installation

#### Step 1.1: Download OS Image
1. Visit [Sipeed LicheeRV Nano Wiki](https://wiki.sipeed.com/hardware/en/lichee/RV_Nano/1_intro.html)
2. Download the latest **Ubuntu/Debian** image (not Buildroot for PicoClaw)
   - Recommended: `licheervnano_ubuntu_jammy_*.img.gz`
3. Extract the image: `gunzip licheervnano_ubuntu_jammy_*.img.gz`

#### Step 1.2: Flash to SD Card
**Using Raspberry Pi Imager (cross-platform):**
1. Install [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
2. Choose "Use custom" and select the extracted `.img` file
3. Select SD card and write

**Using command line (macOS/Linux):**
```bash
# Identify SD card (BE CAREFUL: wrong device = data loss!)
diskutil list  # macOS
lsblk          # Linux

# Unmount SD card
diskutil unmountDisk /dev/diskN  # macOS
sudo umount /dev/sdX*            # Linux

# Write image (replace sdX with correct device)
sudo dd if=image.img of=/dev/sdX bs=4M status=progress
sync
```

#### Step 1.3: First Boot
1. Insert SD card into LicheeRV Nano
2. Connect Ethernet (if using E edition) or WiFi will auto-connect (W edition)
3. Power on via USB-C
4. Wait 1-2 minutes for first boot setup

#### Step 1.4: Find Board IP
**Option 1: Check router DHCP client list**
- Login to your router admin page
- Look for device named "lichee" or "ubuntu"

**Option 2: Network scan**
```bash
# Scan local network (adjust range for your subnet)
nmap -sn 192.168.178.0/24  # Replace with your subnet
# or
arp -a | grep -i lichee
```

**Option 3: Serial console (if no network)**
- Connect USB-UART adapter to board's UART pins
- Use serial terminal (115200 baud)
- Login and run `ip addr show`

---

### Phase 2: Initial Configuration

#### Step 2.1: SSH Access
```bash
# Connect via SSH (default credentials)
ssh root@<board-ip>
# Password: root (CHANGE IMMEDIATELY!)
```

#### Step 2.2: Change Root Password
```bash
passwd root
# Enter new password twice
```

#### Step 2.3: Update System
```bash
apt update && apt upgrade -y
apt install -y curl wget git htop net-tools
```

#### Step 2.4: Configure Network (Optional)
```bash
# Set static IP (optional)
nano /etc/netplan/01-netcfg.yaml
```
Example static IP config:
```yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: no
      addresses: [192.168.178.154/24]
      gateway4: 192.168.178.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
```
Apply: `netplan apply`

---

### Phase 3: PicoClaw Installation

#### Step 3.1: Install PicoClaw Binary
```bash
# Download latest release for riscv64
cd /tmp
curl -L -o picoclaw_Linux_riscv64.tar.gz \
  https://github.com/sipeed/picoclaw/releases/latest/download/picoclaw_Linux_riscv64.tar.gz

# Extract and install
tar -axf picoclaw_Linux_riscv64.tar.gz
chmod +x picoclaw
mv picoclaw /usr/local/bin/

# Verify installation
picoclaw version
```

#### Step 3.2: Initialize Configuration
```bash
picoclaw onboard
# Creates ~/.picoclaw/config.json and workspace
```

#### Step 3.3: Configure Telegram Bot
1. **Get bot token from @BotFather** (if you don't have one):
   - Open Telegram, search for @BotFather
   - `/newbot` → follow instructions
   - Save the token (format: `123456789:ABCdef...`)

2. **Edit config file:**
   ```bash
   nano /root/.picoclaw/config.json
   ```

3. **Update Telegram section:**
   ```json
   "telegram": {
     "enabled": true,
     "token": "YOUR_BOT_TOKEN_HERE",
     "allow_from": [YOUR_TELEGRAM_USER_ID],
     ...
   }
   ```
   
   **Find your Telegram User ID:**
   - Message @userinfobot on Telegram
   - Or use @RawDataBot

#### Step 3.4: Configure LLM Provider
PicoClaw works with Kilo-Free (no API key needed) or other providers:

**Option A: Kilo-Free (default, no setup)**
```json
"agents": {
  "defaults": {
    "model_name": "kilo-free"
  }
}
```

**Option B: OpenAI/Anthropic/etc.**
Add your API key to the `model_list` section.

#### Step 3.5: Test PicoClaw
```bash
# Test agent directly
picoclaw agent -m "Hello, test"

# Test Telegram (send message to your bot)
# Should receive response in Telegram
```

---

### Phase 4: Production Setup

#### Step 4.1: Create Systemd Service
```bash
cat > /etc/systemd/system/picoclaw.service << 'EOF'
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
```

#### Step 4.2: Enable and Start Service
```bash
systemctl daemon-reload
systemctl enable picoclaw.service
systemctl start picoclaw.service

# Check status
systemctl status picoclaw.service
journalctl -u picoclaw.service -f  # View logs
```

#### Step 4.3: Auto-start on Boot
Service is already enabled with `systemctl enable`. It will start automatically on boot.

#### Step 4.4: Monitor and Maintain
```bash
# View logs
journalctl -u picoclaw.service -f

# Restart service
systemctl restart picoclaw.service

# Stop service
systemctl stop picoclaw.service

# Check resource usage
htop
picoclaw status
```

---

## Automated Setup Script

For faster setup, use the automated script:

```bash
# Download setup script
curl -O https://raw.githubusercontent.com/your-repo/licheerv-setup/main/setup.sh

# Make executable
chmod +x setup.sh

# Run with your Telegram bot token
./setup.sh --token YOUR_BOT_TOKEN --user-id YOUR_USER_ID
```

The script automates:
- System updates
- PicoClaw installation
- Configuration setup
- Systemd service creation
- Firewall rules (if needed)

---

## Troubleshooting

### Issue: Cannot SSH to board
**Symptoms:** Connection refused or timeout
**Solutions:**
1. Check board power LED (should be solid)
2. Verify IP address with network scan
3. Try serial console if available
4. Check Ethernet cable/WiFi connection
5. Re-flash OS image if corrupted

### Issue: PicoClaw won't start
**Symptoms:** Service fails or exits immediately
**Solutions:**
```bash
# Check logs for errors
journalctl -u picoclaw.service -n 50

# Common fixes:
# 1. Port 18790 already in use
netstat -tlnp | grep 18790
# Kill existing process
pkill picoclaw

# 2. Config file syntax error
picoclaw onboard  # Re-generate config

# 3. Permission issues
chown -R root:root /root/.picoclaw
```

### Issue: Telegram bot not responding
**Symptoms:** Bot receives messages but no reply
**Solutions:**
1. Verify bot token is correct
2. Check user ID is in `allow_from` list
3. Check logs for Telegram errors
4. Ensure gateway is running: `systemctl status picoclaw`

### Issue: WebUI returns 404
**Symptoms:** `http://<ip>:18790/` shows "404 page not found"
**Explanation:** This is normal! Gateway provides API endpoints, not web interface. Use:
- Telegram bot for interaction
- CLI: `picoclaw agent`
- WebUI Launcher (separate installation)

### Issue: Out of memory
**Symptoms:** System freezes or OOM killer messages
**Solutions:**
1. Add swap space:
   ```bash
   fallocate -l 1G /swapfile
   chmod 600 /swapfile
   mkswap /swapfile
   swapon /swapfile
   echo '/swapfile none swap sw 0 0' >> /etc/fstab
   ```
2. Reduce PicoClaw memory usage in config
3. Use smaller LLM models

---

## Advanced Configuration

### Custom Gateway Port
Edit `/root/.picoclaw/config.json`:
```json
"gateway": {
  "host": "0.0.0.0",
  "port": 18800  // Change from default 18790
}
```
Restart service: `systemctl restart picoclaw`

### Multiple Telegram Bots
Configure multiple channels in config.json under `channels`.

### Remote Access (Port Forwarding)
For accessing WebUI/API from internet:
1. Set up port forwarding on router
2. Use dynamic DNS if no static IP
3. Consider VPN for security

### Backup Configuration
```bash
# Backup config
cp /root/.picoclaw/config.json /root/.picoclaw/config.json.backup

# Backup entire setup
tar -czf picoclaw-backup.tar.gz /root/.picoclaw /etc/systemd/system/picoclaw.service
```

---

## Resources

### Official Documentation
- [PicoClaw GitHub](https://github.com/sipeed/picoclaw)
- [PicoClaw Docs](https://docs.picoclaw.io)
- [LicheeRV Nano Wiki](https://wiki.sipeed.com/hardware/en/lichee/RV_Nano/)

### Community
- [PicoClaw Discord](https://discord.gg/V4sAZ9XWpN)
- [Sipeed Forum](https://forum.sipeed.com)

### Related Skills
- [PicoClaw Advanced Configuration](../picoclaw-advanced/)
- [RISC-V Development](../riscv-development/)

### Files in This Skill
- `scripts/setup.sh` - Automated setup script
- `resources/config-template.json` - Config template
- `resources/backup-script.sh` - Backup utility

---

**Created**: 2026-03-29
**Version**: 1.0.0
**Category**: Hardware Setup
**Difficulty**: Intermediate
**Estimated Time**: 30-60 minutes (first time)
**Hardware**: LicheeRV Nano (RISC-V SG2002)
**Software**: PicoClaw v0.2.4+
