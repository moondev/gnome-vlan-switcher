#!/bin/bash

# GNOME VLAN Switcher Extension Uninstaller

set -e

EXTENSION_UUID="vlan-switcher@darcato.github.io"
USER_EXTENSIONS_DIR="$HOME/.local/share/gnome-shell/extensions"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

echo "=========================================="
echo "  GNOME VLAN Switcher Extension Uninstaller"
echo "=========================================="
echo ""

# Disable the extension
print_status "Disabling extension..."
if command -v gsettings >/dev/null 2>&1; then
    ENABLED_EXTENSIONS=$(gsettings get org.gnome.shell enabled-extensions)
    if echo "$ENABLED_EXTENSIONS" | grep -q "$EXTENSION_UUID"; then
        # Remove from enabled extensions
        NEW_EXTENSIONS=$(echo "$ENABLED_EXTENSIONS" | sed "s/, '$EXTENSION_UUID'//" | sed "s/'$EXTENSION_UUID', //" | sed "s/\\['$EXTENSION_UUID'\\]/@as []/")
        gsettings set org.gnome.shell enabled-extensions "$NEW_EXTENSIONS"
        print_success "Extension disabled"
    else
        print_status "Extension was not enabled"
    fi
else
    print_error "gsettings not found. Please disable the extension manually through GNOME Extensions app."
fi

# Remove extension files
if [[ -d "$USER_EXTENSIONS_DIR/$EXTENSION_UUID" ]]; then
    print_status "Removing extension files..."
    rm -rf "$USER_EXTENSIONS_DIR/$EXTENSION_UUID"
    print_success "Extension files removed"
else
    print_status "Extension files not found"
fi

echo ""
print_success "Uninstallation complete!"
print_status "You may need to restart GNOME Shell for changes to take effect"
echo ""
