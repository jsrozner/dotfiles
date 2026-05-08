#!/bin/bash

## important personal config

# screenshots loc
target_screenshot_loc="/Users/jsrozner/google_drive/_jsrozner_docs/local_sync/Screenshots"
[[ -d "${target_screenshot_loc}" ]] || echo "** ERROR ** target screenshot loc, ${target_screenshot_loc} does not exist"
defaults write com.apple.screencapture location ${target_screenshot_loc} && killall SystemUIServer
unset target_screenshot_loc

## shortcuts
# new terminal at folder - ctrl + y
defaults write "pbs" "NSServicesStatus" '{"com.apple.Term inal - New Terminal Tab at Folder - newTerminalAtFolder"={"enabled_context_menu"=0;"enabled_services_menu"=0;"key_equivalent"="@~^$y";"presentation_modes"={ContextMenu=0;ServicesMenu=0;};};"com.apple.Terminal - New Terminal at Folder - newTerminalAtFolder"={"key_equivalent"="^y";};}'
# add tags in finder ctl - t
defaults write "com.apple.finder" "NSUserKeyEquivalents" '{"Tags..."="^t";}'
# don't add periods with double space

## keyboard
defaults write "Apple Global Domain" "NSAutomaticPeriodSubstitutionEnabled" '0'
# This seems to show special character selection? See link: https://apple.stackexchange.com/questions/332769/macos-disable-popup-showing-accented-characters-when-holding-down-a-key
defaults write -g ApplePressAndHoldEnabled -bool False

# todo: not sure about these 3; they might not do what we want
# defaults write "com.apple.Accessibility" "FullKeyboardAccessEnabled" '1'
# defaults write "com.apple.universalaccess" "keyboardAccessEnabled" '1'
# defaults write "com.apple.universalaccess" "keyboardAccessPassthroughMode" '0'
# todo
# defaults write "com.apple.FullKeyboardAccess4.local" '{SCRCUserDefaultsFKNHotKeySettings={};SCRCUserDefaultsFKNKeyboardMode=0;SCRCUserDefaultsPlannedShutdownSuccessful=0;SCRCUserDefaultsStartupOptions=0;}'

## finder / dialogs
defaults write "Apple Global Domain" "NSCloseAlwaysConfirmsChanges" '1'
defaults write com.apple.finder AppleWindowTabbingMode -string always
# save dialog
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode -bool true
defaults write NSGlobalDomain NSNavPanelExpandedStateForSaveMode2 -bool true

## os misc
defaults write com.apple.PowerChime ChimeOnNoHardware -bool true && killall PowerChime
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool TRUE

## menu bar
# want sound to always show in menu bar
# note that “when active” does not seem to get written to a preference file that I can find…instead it changes based on when it is active, which means that copying the controlcenter pref file might not work
defaults write "com.apple.controlcenter" "NSStatusItem Visible Sound" '1'

## trackpad
defaults write "Apple Global Domain" "com.apple.trackpad.scaling" '3'
defaults write "com.apple.driver.AppleBluetoothMultitouch.trackpad" "TrackpadThreeFingerTapGesture" '2'
defaults write "com.apple.AppleMultitouchTrackpad" "TrackpadThreeFingerTapGesture" '2'
defaults write "Apple Global Domain" "com.apple.trackpad.forceClick" '0'

## dock
defaults write com.apple.dock persistent-apps -array
defaults write com.apple.dock autohide -bool true



# manual
# Terminal - use option as meta key
# Mail.app - use google chrome as default mailto
