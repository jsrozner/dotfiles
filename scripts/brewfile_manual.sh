#!/bin/bash

# this script created 2024/01/10 during migration from original MBP (m1x)
# to new MBP (m3x) since we did not have a saved brewfile to work from
# it should copy most of the installed packages (though not version or other
# config options) into a brewfile that can then be installed from

# Check if the correct number of arguments (2) are provided
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <external_volume_directory> <output_brewfile_path>"
    exit 1
fi

# Define the main Homebrew directories
EXTERNAL_DRIVE="$1"
CELLAR_DIR="${EXTERNAL_DRIVE}/opt/homebrew/Cellar"
TAPS_DIR="${EXTERNAL_DRIVE}/opt/homebrew/Library/Taps"
CASKROOM_DIR="${EXTERNAL_DRIVE}/opt/homebrew/Caskroom"

# Check if the directories exist
if [ ! -d "$CELLAR_DIR" ] || [ ! -d "$TAPS_DIR" ] || [ ! -d "$CASKROOM_DIR" ]; then
    echo "One or more required Homebrew directories not found."
    exit 1
fi

# Create or clear the Brewfile
BREWFILE="$2"
> "$BREWFILE"

# Process formulae
echo "Processing formulae..."
for formula in "$CELLAR_DIR"/*; do
    formula_name=$(basename "$formula")
    echo "brew \"$formula_name\"" >> "$BREWFILE"
done

# Process taps
echo "Processing taps..."
for tap in "$TAPS_DIR"/*/*; do
    tap_name=$(basename "$(dirname "$tap")")/$(basename "$tap")
    echo "tap \"$tap_name\"" >> "$BREWFILE"
done

# Process casks
echo "Processing casks..."
for cask in "$CASKROOM_DIR"/*; do
    cask_name=$(basename "$cask")
    echo "cask \"$cask_name\"" >> "$BREWFILE"
done

echo "Brewfile generated successfully: $BREWFILE"
