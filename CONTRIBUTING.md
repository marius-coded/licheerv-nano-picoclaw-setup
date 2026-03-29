# Contributing to LicheeRV Nano PicoClaw Setup

Thank you for your interest in contributing! This guide will help you get started.

## 🤝 How to Contribute

### Reporting Issues

1. **Check existing issues** first to avoid duplicates
2. **Create a new issue** with:
   - Clear description of the problem
   - Steps to reproduce
   - Expected vs actual behavior
   - System information (OS, board version, etc.)
   - Logs if applicable

### Suggesting Features

1. Open an issue with the "enhancement" label
2. Describe the feature and its use case
3. Explain why it would be useful

### Submitting Changes

1. **Fork the repository**
2. **Create a feature branch**:
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Make your changes**
4. **Test thoroughly** on actual hardware if possible
5. **Commit your changes**:
   ```bash
   git commit -m "Add amazing feature"
   ```
6. **Push to your fork**:
   ```bash
   git push origin feature/amazing-feature
   ```
7. **Open a Pull Request**

## 📝 Development Guidelines

### Code Style

**Shell Scripts:**
- Use `#!/bin/bash` shebang
- Follow [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html)
- Use `set -e` for error handling
- Add comments for complex logic

**Documentation:**
- Use Markdown
- Keep lines under 80 characters when possible
- Use clear, concise language
- Include examples

### Testing

Before submitting changes:
1. Test on actual LicheeRV Nano hardware if possible
2. Verify scripts run without errors
3. Check all links in documentation
4. Test with different configurations

### Commit Messages

Use clear, descriptive commit messages:
```
Add Telegram bot configuration wizard

- Implements interactive setup for Telegram bot
- Validates token format before saving
- Adds user ID auto-detection option
```

## 🏗️ Project Structure

```
licheerv-nano-picoclaw-setup/
├── SKILL.md                  # Main documentation (Claude Code Skill)
├── README.md                 # Repository README
├── scripts/
│   ├── setup.sh             # Main setup script
│   ├── backup.sh            # Backup utility
│   └── update.sh            # Update script
└── resources/
    └── config-template.json # Configuration template
```

## 🐛 Bug Reports

When reporting bugs, include:

1. **Hardware:** LicheeRV Nano E/W edition
2. **OS:** Ubuntu/Debian version
3. **PicoClaw Version:** Output of `picoclaw version`
4. **Error Messages:** Full error output
5. **Steps to Reproduce:** Detailed steps

## ✨ Feature Requests

We welcome feature requests! Please:

1. Check if the feature already exists
2. Explain the use case clearly
3. Consider security implications
4. Suggest implementation approach if possible

## 📚 Documentation

Documentation improvements are always welcome:

- Fix typos or grammatical errors
- Add examples or clarifications
- Translate to other languages
- Improve troubleshooting guides

## 🔒 Security

**DO NOT** include in pull requests:
- API keys or tokens
- Passwords
- Personal information
- Sensitive configuration data

Report security issues privately via email.

## 📋 Pull Request Checklist

- [ ] Code follows project style guidelines
- [ ] Documentation updated if needed
- [ ] Changes tested on hardware (if possible)
- [ ] No sensitive data included
- [ ] Commit messages are clear
- [ ] PR description explains changes

## 🙏 Acknowledgments

Thank you to all contributors! Your help makes this project better for everyone.

## 📞 Questions?

- Open an issue for questions
- Join [PicoClaw Discord](https://discord.gg/V4sAZ9XWpN)
- Check [PicoClaw Documentation](https://docs.picoclaw.io)

---

**Happy Contributing!** 🚀