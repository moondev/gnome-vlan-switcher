#!/bin/bash

# GNOME VLAN Switcher Extension Installer
# This script installs the extension and restarts GNOME Shell

set -e

EXTENSION_UUID="vlan-switcher@darcato.github.io"
EXTENSION_NAME="VLAN Switcher"
GNOME_SHELL_PID=""
USER_EXTENSIONS_DIR=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if running as root
check_root() {
    if [[ $EUID -eq 0 ]]; then
        print_error "This script should not be run as root"
        print_error "Please run it as a regular user"
        exit 1
    fi
}

# Function to detect GNOME Shell version
detect_gnome_version() {
    if command -v gnome-shell >/dev/null 2>&1; then
        GNOME_VERSION=$(gnome-shell --version | grep -oP '\d+\.\d+' | head -1)
        print_status "Detected GNOME Shell version: $GNOME_VERSION"
        
        if [[ "$GNOME_VERSION" == "48" ]]; then
            print_success "GNOME Shell 48 detected - extension is compatible"
        else
            print_warning "GNOME Shell $GNOME_VERSION detected - extension may not be fully compatible"
        fi
    else
        print_error "GNOME Shell not found. Please ensure you are running GNOME."
        exit 1
    fi
}

# Function to find GNOME Shell process
find_gnome_shell() {
    GNOME_SHELL_PID=$(pgrep -f "gnome-shell" | head -1)
    if [[ -z "$GNOME_SHELL_PID" ]]; then
        print_error "GNOME Shell process not found"
        exit 1
    fi
    print_status "Found GNOME Shell process: $GNOME_SHELL_PID"
}

# Function to determine user extensions directory
get_extensions_dir() {
    USER_EXTENSIONS_DIR="$HOME/.local/share/gnome-shell/extensions"
    if [[ ! -d "$USER_EXTENSIONS_DIR" ]]; then
        mkdir -p "$USER_EXTENSIONS_DIR"
        print_status "Created extensions directory: $USER_EXTENSIONS_DIR"
    fi
}

# Function to remove existing extension
remove_existing() {
    if [[ -d "$USER_EXTENSIONS_DIR/$EXTENSION_UUID" ]]; then
        print_status "Removing existing extension installation..."
        rm -rf "$USER_EXTENSIONS_DIR/$EXTENSION_UUID"
        print_success "Existing extension removed"
    else
        print_status "No existing extension found"
    fi
}

# Function to install extension
install_extension() {
    print_status "Installing extension..."
    
    # Copy extension files
    cp -r . "$USER_EXTENSIONS_DIR/$EXTENSION_UUID/"
    
    # Set proper permissions
    chmod -R 755 "$USER_EXTENSIONS_DIR/$EXTENSION_UUID/"
    
    print_success "Extension installed to $USER_EXTENSIONS_DIR/$EXTENSION_UUID/"
}

# Function to enable extension
enable_extension() {
    print_status "Enabling extension..."
    
    # Use gsettings to enable the extension
    if command -v gsettings >/dev/null 2>&1; then
        # Get current enabled extensions
        ENABLED_EXTENSIONS=$(gsettings get org.gnome.shell enabled-extensions)
        
        # Check if extension is already enabled
        if echo "$ENABLED_EXTENSIONS" | grep -q "$EXTENSION_UUID"; then
            print_status "Extension is already enabled"
        else
            # Add extension to enabled list
            if [[ "$ENABLED_EXTENSIONS" == "@as []" ]]; then
                # No extensions enabled yet
                gsettings set org.gnome.shell enabled-extensions "['$EXTENSION_UUID']"
            else
                # Add to existing list
                NEW_EXTENSIONS=$(echo "$ENABLED_EXTENSIONS" | sed "s/]/, '$EXTENSION_UUID']/")
                gsettings set org.gnome.shell enabled-extensions "$NEW_EXTENSIONS"
            fi
            print_success "Extension enabled"
        fi
    else
        print_error "gsettings not found. Please enable the extension manually through GNOME Extensions app."
    fi
}

# Function to restart GNOME Shell
restart_gnome_shell() {
    print_status "Restarting GNOME Shell..."
    
    # Try to restart GNOME Shell using busctl
    if command -v busctl >/dev/null 2>&1; then
        print_status "Attempting to restart GNOME Shell via D-Bus..."
        if busctl call --user org.gnome.Shell /org/gnome/Shell org.gnome.Shell Eval s 'Meta.restart("Restarting…")' >/dev/null 2>&1; then
            print_success "GNOME Shell restart initiated via D-Bus"
            return 0
        fi
    fi
    
    # Fallback: kill and let systemd restart
    print_status "Using fallback restart method..."
    if [[ -n "$GNOME_SHELL_PID" ]]; then
        kill "$GNOME_SHELL_PID"
        print_success "GNOME Shell process killed - it should restart automatically"
    else
        print_warning "Could not restart GNOME Shell automatically"
        print_warning "Please log out and log back in, or restart your session"
    fi
}

# Function to verify installation
verify_installation() {
    print_status "Verifying installation..."
    
    if [[ -d "$USER_EXTENSIONS_DIR/$EXTENSION_UUID" ]]; then
        print_success "Extension files are in place"
    else
        print_error "Extension files not found"
        return 1
    fi
    
    # Check if extension is enabled
    if command -v gsettings >/dev/null 2>&1; then
        ENABLED_EXTENSIONS=$(gsettings get org.gnome.shell enabled-extensions)
        if echo "$ENABLED_EXTENSIONS" | grep -q "$EXTENSION_UUID"; then
            print_success "Extension is enabled"
        else
            print_warning "Extension may not be enabled"
        fi
    fi
    
    return 0
}

# Main installation process
main() {
    echo "=========================================="
    echo "  GNOME VLAN Switcher Extension Installer"
    echo "=========================================="
    echo ""
    
    check_root
    detect_gnome_version
    find_gnome_shell
    get_extensions_dir
    
    print_status "Starting installation process..."
    
    remove_existing
    install_extension
    enable_extension
    
    print_status "Installation completed successfully!"
    
    echo ""
    print_status "The extension will be available after GNOME Shell restarts."
    echo ""
    
    read -p "Do you want to restart GNOME Shell now? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        restart_gnome_shell
    else
        print_warning "Please restart GNOME Shell manually to use the extension"
        print_warning "You can do this by logging out and back in, or restarting your session"
    fi
    
    echo ""
    print_success "Installation complete! Look for '$EXTENSION_NAME' in your system menu."
    echo ""
}

# Run main function
main "$@"
