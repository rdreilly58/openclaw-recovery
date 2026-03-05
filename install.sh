#!/bin/bash

# OpenClaw Recovery App Installation Script

echo "🔧 OpenClaw Recovery App Installer"
echo "=================================="

# Build the app
echo "Building app..."
cd ~/Documents/MacDevelopment/OpenClawRecovery
xcodebuild -project OpenClawRecovery.xcodeproj -scheme OpenClawRecovery -configuration Release clean build

if [ $? -ne 0 ]; then
    echo "❌ Build failed!"
    exit 1
fi

# Copy to Applications
echo "Installing to Applications..."
cp -r ~/Library/Developer/Xcode/DerivedData/OpenClawRecovery-*/Build/Products/Release/OpenClawRecovery.app /Applications/

if [ $? -eq 0 ]; then
    echo "✅ App installed to /Applications/OpenClawRecovery.app"
else
    echo "❌ Installation failed!"
    exit 1
fi

# Ask if user wants to add to login items
echo ""
read -p "Add to login items (start at boot)? (y/N): " add_login

if [[ $add_login =~ ^[Yy]$ ]]; then
    osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"/Applications/OpenClawRecovery.app\", hidden:false}"
    echo "✅ Added to login items"
fi

# Launch the app
echo ""
read -p "Launch OpenClaw Recovery now? (Y/n): " launch_now

if [[ ! $launch_now =~ ^[Nn]$ ]]; then
    open -a OpenClawRecovery
    echo "✅ Launched OpenClaw Recovery"
    echo ""
    echo "Look for the wrench icon (🔧) in your menu bar!"
fi

echo ""
echo "🎯 Installation complete!"
echo ""
echo "Features:"
echo "• Revert to latest backup (openclaw.json.bak)"
echo "• Revert to previous backup (openclaw.json.bak.1)" 
echo "• Current config saved as autopsy file for debugging"
echo "• Automatic OpenClaw restart after recovery"
echo "• Quick access to config directory"