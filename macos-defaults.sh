#!/bin/bash
# macOS defaults
# Run this script to apply macOS system preferences

echo "Applying macOS defaults..."

# Menu bar - 24 hour clock
defaults write NSGlobalDomain AppleICUForce24HourTime -bool true

# Finder - Show path bar at bottom of window
defaults write com.apple.finder ShowPathbar -bool true

# Finder - Show status bar at bottom of window  
defaults write com.apple.finder ShowStatusBar -bool true

# Finder - Show full POSIX path in title bar
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true

# Restart Finder to apply changes
killall Finder

echo "macOS defaults applied successfully!"
echo "Note: Some changes may require logout/restart to take effect."
