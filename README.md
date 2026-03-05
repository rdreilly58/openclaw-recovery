# OpenClaw Recovery

A macOS menu bar utility for quickly recovering OpenClaw configurations when something goes wrong. Built with SwiftUI for seamless integration with macOS.

## Overview

OpenClaw Recovery provides a safety net for OpenClaw configuration management. When OpenClaw fails to start due to configuration issues, this app offers one-click recovery from backup configurations directly from your menu bar.

## Features

🔧 **Menu Bar Integration** - Always accessible from your menu bar with a wrench emoji (🔧)

🔄 **Dual Recovery Options:**
- **Latest Backup** (`openclaw.json.bak`) - Most recent configuration
- **Previous Backup** (`openclaw.json.bak.1`) - One step back in time

🔍 **Forensic Mode** - Current broken config preserved as timestamped autopsy files

🚀 **Automated Recovery** - Complete process: backup → restore → kill → restart OpenClaw

📁 **Direct Access** - One-click access to OpenClaw config directory

⚡ **Background Operation** - Non-blocking recovery with status feedback

## Installation

### Option 1: Automated Installation
```bash
cd ~/Documents/MacDevelopment/OpenClawRecovery
chmod +x install.sh
./install.sh
```

### Option 2: Manual Installation
```bash
# Build the app
xcodebuild -project OpenClawRecovery.xcodeproj -scheme OpenClawRecovery -configuration Release clean build

# Install to Applications
cp -r ~/Library/Developer/Xcode/DerivedData/OpenClawRecovery-*/Build/Products/Release/OpenClawRecovery.app /Applications/

# Launch
open -a OpenClawRecovery
```

### Option 3: Login Item (Auto-start)
```bash
# Add to login items for automatic startup
osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"/Applications/OpenClawRecovery.app\", hidden:false}"
```

## Usage

### Basic Recovery
1. **Locate** the 🔧 icon in your menu bar (top-right area)
2. **Click** the icon to open the recovery popover
3. **Select** your recovery option:
   - `Latest Backup` - Restores from `openclaw.json.bak`
   - `Previous Backup` - Restores from `openclaw.json.bak.1`
4. **Wait** for the recovery process to complete (~5-10 seconds)
5. **Verify** OpenClaw is running normally

### Additional Actions
- **Config Directory** - Click "Show Config Directory" to open `~/.openclaw/` in Finder
- **Status Monitoring** - App shows real-time status during recovery process

## Architecture

### App Structure
```
OpenClawRecovery/
├── OpenClawRecovery/
│   ├── App.swift                      # Main app + menu bar setup
│   ├── ContentView.swift              # Recovery UI and business logic
│   ├── Assets.xcassets/               # App icons and colors
│   └── OpenClawRecovery.entitlements  # Security permissions
├── OpenClawRecovery.xcodeproj/        # Xcode project
├── install.sh                         # Automated installer script
├── README.md                          # This documentation
└── SUMMARY.md                         # Development notes
```

### Technical Details

**Menu Bar Implementation:**
- Uses `NSStatusBar` with `NSStatusItem`
- Text-based icon (🔧) for reliable visibility
- Popover UI with `NSHostingController` + SwiftUI

**Security Model:**
- App Sandbox enabled with file access permissions
- Entitlements for user-selected file read/write
- Automation permissions for AppleEvents

**Recovery Algorithm:**
1. **Validation** - Check backup file existence
2. **Preservation** - Create timestamped autopsy file
3. **Restoration** - Copy backup to active config location
4. **Process Management** - Kill existing OpenClaw processes
5. **Restart** - Launch fresh OpenClaw instance
6. **Verification** - Confirm successful startup

## File Management

### OpenClaw Configuration Files
```
~/.openclaw/
├── openclaw.json                 # Active configuration
├── openclaw.json.bak            # Latest backup (automatic)
├── openclaw.json.bak.1          # Previous backup
├── openclaw.json.bak.2          # Earlier backup
├── openclaw.json.bak.3          # Even earlier backup
└── openclaw.json.autopsy-*      # Forensic preservation files
```

### Autopsy File Naming
Pattern: `openclaw.json.autopsy-YYYYMMDD-HHMMSS`
- Example: `openclaw.json.autopsy-20260305-143022`
- Preserves exact state at time of recovery
- Enables post-mortem debugging of configuration issues

## Requirements

### System Requirements
- **macOS:** 14.0+ (Sonoma or later)
- **Architecture:** Universal (Apple Silicon + Intel)
- **RAM:** Minimal (<50MB runtime footprint)

### Dependencies
- **OpenClaw:** Must be installed at `/opt/homebrew/bin/openclaw`
- **Backup Files:** At least one `.bak` file in `~/.openclaw/`
- **Permissions:** File system access, process management

### Development Requirements
- **Xcode:** 16.0+ 
- **Swift:** 5.0+
- **Developer Account:** For code signing (local development)

## Troubleshooting

### Common Issues

**🔧 Icon Not Appearing**
```bash
# Check if app is running
ps aux | grep OpenClawRecovery

# Restart the app
pkill -f OpenClawRecovery
open -a OpenClawRecovery
```

**Recovery Fails**
```bash
# Verify OpenClaw installation
which openclaw
ls -la /opt/homebrew/bin/openclaw

# Check backup files
ls -la ~/.openclaw/openclaw.json.bak*

# Check permissions
ls -la ~/.openclaw/openclaw.json
```

**OpenClaw Won't Restart**
```bash
# Manual restart
openclaw gateway start

# Check status
openclaw status

# View logs
tail -f ~/.openclaw/logs/gateway.log
```

### Debug Mode

**Console Logging:**
- App prints status messages to Console.app
- Search for "OpenClaw Recovery" in Console

**Manual Recovery Process:**
```bash
cd ~/.openclaw
timestamp=$(date +%Y%m%d-%H%M%S)

# Preserve current config
cp openclaw.json openclaw.json.autopsy-manual-$timestamp

# Restore from backup
cp openclaw.json.bak openclaw.json

# Restart OpenClaw
pkill -f openclaw
sleep 2
openclaw gateway start
```

## Development

### Building from Source
```bash
git clone https://github.com/rdreilly58/openclaw-recovery.git
cd openclaw-recovery
xcodebuild -project OpenClawRecovery.xcodeproj -scheme OpenClawRecovery clean build
```

### Code Structure

**App.swift** - Application lifecycle and menu bar setup
- `NSApplicationDelegate` for app lifecycle
- `NSStatusBar` integration
- Popover management

**ContentView.swift** - User interface and recovery logic
- SwiftUI interface with recovery buttons
- File system operations (backup, restore)
- Process management (kill, restart)
- Status feedback and error handling

### Contributing

1. Fork the repository
2. Create a feature branch
3. Test thoroughly on your OpenClaw setup
4. Submit a pull request with detailed description

## License

MIT License - See LICENSE file for details.

## Support

- **Issues:** [GitHub Issues](https://github.com/rdreilly58/openclaw-recovery/issues)
- **Discussions:** [GitHub Discussions](https://github.com/rdreilly58/openclaw-recovery/discussions)
- **OpenClaw:** [OpenClaw Community](https://discord.com/invite/clawd)

---

**⚠️ Important:** This app modifies OpenClaw configuration files. Always ensure you have recent backups before using any recovery tools. The app preserves your current configuration as autopsy files, but manual backups are recommended for critical setups.