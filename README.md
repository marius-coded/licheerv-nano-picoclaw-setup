# LicheeRV Nano PicoClaw Setup

🚀 **Complete automated setup guide for running PicoClaw AI assistant on LicheeRV Nano (RISC-V) single-board computer.**

This repository provides everything you need to set up a LicheeRV Nano from scratch with PicoClaw - an ultra-lightweight AI assistant that runs on $10 hardware with <10MB RAM.

## 🎯 What You Get

- **Automated Setup Script** - One-command installation of PicoClaw
- **Telegram Bot Integration** - Chat with your AI via Telegram
- **Systemd Service** - Auto-start on boot, automatic restart on failure
- **Backup & Update Scripts** - Easy maintenance
- **Complete Documentation** - From OS installation to production deployment

## 📋 Prerequisites

- LicheeRV Nano board (E or W edition)
- MicroSD card (≥8GB recommended)
- USB-C power supply (5V/2A)
- Ethernet cable or WiFi connection
- Telegram account

## 🚀 Quick Start

### 1. Install OS (One-time setup)

Download the latest Ubuntu/Debian image from [Sipeed Wiki](https://wiki.sipeed.com/hardware/en/lichee/RV_Nano/1_intro.html) and flash it to your SD card.

### 2. First Boot & SSH

```bash
# Find your board's IP (check router or use nmap)
ssh root@<board-ip>  # Default password: root
```

### 3. Run Automated Setup

```bash
# Download and run the setup script
curl -O https://raw.githubusercontent.com/YOUR_USERNAME/licheerv-nano-picoclaw-setup/main/scripts/setup.sh
chmod +x setup.sh
./setup.sh --token YOUR_TELEGRAM_BOT_TOKEN --user-id YOUR_USER_ID
```

**That's it!** Your PicoClaw instance is now running with Telegram integration.

## 📁 Repository Structure

```
licheerv-nano-picoclaw-setup/
├── README.md                 # This file
├── LICENSE                   # MIT License
├── SKILL.md                  # Claude Code Skill (full documentation)
├── scripts/
│   ├── setup.sh             # Main automated setup script
│   ├── backup.sh            # Backup configuration
│   └── update.sh            # Update PicoClaw to latest version
└── resources/
    └── config-template.json # Configuration template
```

## 🔧 Setup Options

The setup script supports various options:

```bash
./setup.sh --help

# Basic setup with Telegram
./setup.sh --token "123456789:ABC..." --user-id "123456789"

# Custom gateway port
./setup.sh --token "YOUR_TOKEN" --port 18800

# Without Telegram (CLI only)
./setup.sh --no-telegram

# Custom LLM provider
./setup.sh --token "YOUR_TOKEN" --provider "openai"
```

## 🤖 Getting Telegram Bot Token

1. Open Telegram and search for `@BotFather`
2. Send `/newbot` and follow instructions
3. Save the token (format: `123456789:ABCdefGHIjkl...`)
4. Get your user ID from `@userinfobot`

## ⚙️ Configuration

After setup, edit configuration at `/root/.picoclaw/config.json`:

```json
{
  "channels": {
    "telegram": {
      "enabled": true,
      "token": "YOUR_TOKEN",
      "allow_from": ["YOUR_USER_ID"]
    }
  }
}
```

## 📚 Documentation

- **[SKILL.md](SKILL.md)** - Complete step-by-step guide with troubleshooting
- **[PicoClaw Documentation](https://docs.picoclaw.io)** - Official PicoClaw docs
- **[LicheeRV Nano Wiki](https://wiki.sipeed.com/hardware/en/lichee/RV_Nano/)** - Hardware documentation

## 🛠️ Maintenance

### Backup Configuration
```bash
/usr/local/bin/backup-picoclaw.sh
# Creates backup in /root/backups/
```

### Update PicoClaw
```bash
/usr/local/bin/update-picoclaw.sh
# Updates to latest version automatically
```

### Check Service Status
```bash
systemctl status picoclaw.service
journalctl -u picoclaw.service -f  # View logs
```

## 🐛 Troubleshooting

### Common Issues

**Cannot SSH to board:**
- Check IP address in router admin
- Verify Ethernet/WiFi connection
- Try serial console if available

**PicoClaw won't start:**
```bash
# Check logs
journalctl -u picoclaw.service -n 50

# Common fix: port already in use
netstat -tlnp | grep 18790
pkill picoclaw
systemctl restart picoclaw.service
```

**Telegram bot not responding:**
- Verify bot token is correct
- Check user ID in `allow_from` list
- Ensure gateway is running

See [SKILL.md](SKILL.md) for detailed troubleshooting.

## 📊 System Requirements

| Requirement | Minimum | Recommended |
|------------|---------|-------------|
| RAM | 10MB free | 32MB+ free |
| Storage | 20MB | 50MB+ |
| CPU | 0.6GHz single-core | - |
| Network | Required for LLM API calls | Ethernet or WiFi |

## 🤝 Contributing

Contributions are welcome! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Related Projects

- [PicoClaw](https://github.com/sipeed/picoclaw) - The AI assistant itself
- [LicheeRV Nano](https://wiki.sipeed.com/hardware/en/lichee/RV_Nano/) - Hardware documentation
- [Claude Code Skills](https://docs.claude.com/en/docs/claude-code) - Skill system documentation

## ⭐ Support

If this project helped you, please give it a star! For issues and questions:

- [GitHub Issues](https://github.com/YOUR_USERNAME/licheerv-nano-picoclaw-setup/issues)
- [PicoClaw Discord](https://discord.gg/V4sAZ9XWpN)

## 📈 Stats

- **Hardware Cost**: ~$10 (LicheeRV Nano)
- **RAM Usage**: <10MB
- **Boot Time**: <1 second
- **Setup Time**: ~5 minutes (automated)

---

**Built with ❤️ for the RISC-V community**