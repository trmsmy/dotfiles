#!/usr/bin/env bash
# macOS preferences. Safe to re-run.
set -euo pipefail

# Keyboard: fast repeat, no press-and-hold accents, no autocorrect or smart punctuation
defaults write NSGlobalDomain KeyRepeat -int 2
defaults write NSGlobalDomain InitialKeyRepeat -int 15
defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false

# Finder
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"
defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"
defaults write com.apple.finder _FXSortFoldersFirst -bool true

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -int 40
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock mru-spaces -bool false

# Screenshots
mkdir -p "$HOME/Screenshots"
defaults write com.apple.screencapture location "$HOME/Screenshots"
defaults write com.apple.screencapture disable-shadow -bool true

# No .DS_Store on network or USB volumes
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

# Rectangle: Maximize on Ctrl+Opt+Return (keyCode 36 = Return, 786432 = Ctrl 262144 + Opt 524288)
# Quit Rectangle first so it doesn't overwrite the change, then reopen it if it was running.
rectangle_was_running=false
if pgrep -xq Rectangle; then rectangle_was_running=true; osascript -e 'quit app "Rectangle"' || true; sleep 1; fi
defaults write com.knollsoft.Rectangle maximize -dict-add keyCode -float 36 modifierFlags -float 786432
if $rectangle_was_running; then open -a Rectangle; fi

# Touch ID for sudo (survives macOS updates via sudo_local)
if [ ! -f /etc/pam.d/sudo_local ] || ! grep -q '^auth.*pam_tid.so' /etc/pam.d/sudo_local; then
  echo "Enabling Touch ID for sudo (asks for your password once)"
  echo "auth       sufficient     pam_tid.so" | sudo tee /etc/pam.d/sudo_local >/dev/null
fi

killall Finder Dock SystemUIServer 2>/dev/null || true
echo "macOS defaults applied. Set Caps Lock -> Control/Escape by hand in Keyboard settings."
