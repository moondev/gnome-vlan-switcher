# GNOME VLAN Switcher

### A GNOME extension to activate and deactivate VLAN connections from the system panel.

<p align="center">
    <img src="./vlan-switcher.jpg" alt="VLAN Switcher">
</p>

## Compatibility

This extension is compatible with GNOME Shell versions:
- 3.36
- 3.38
- 40
- 42
- **48** (Latest)

## Installation

### Quick Install (Recommended)

Use the provided installation script for easy setup:

```bash
# Make sure you're in the extension directory
cd /path/to/gnome-vlan-switcher

# Run the installer
./install.sh
```

The installer will:
- Remove any existing installation
- Install the extension to your user extensions directory
- Enable the extension automatically
- Offer to restart GNOME Shell (no logout required)

### Manual Installation

#### From extensions.gnome.org

This can be installed from the GNOME extensions webpage:

https://extensions.gnome.org/extension/3061/vlan-switcher/

#### From source code

```bash
cd ~/.local/share/gnome-shell/extensions/
rm -rf vlan-switcher@darcato.github.io
git clone https://github.com/moondev/gnome-vlan-switcher vlan-switcher@darcato.github.io
```

Now log out and log back in to reload the extensions.

## Uninstallation

### Quick Uninstall

Use the provided uninstall script:

```bash
./uninstall.sh
```

### Manual Uninstall

```bash
# Disable the extension
gsettings set org.gnome.shell enabled-extensions "$(gsettings get org.gnome.shell enabled-extensions | sed 's/, '\''vlan-switcher@darcato.github.io'\''//' | sed 's/'\''vlan-switcher@darcato.github.io'\'', //' | sed 's/\[vlan-switcher@darcato.github.io\]/@as []/')"

# Remove extension files
rm -rf ~/.local/share/gnome-shell/extensions/vlan-switcher@darcato.github.io
```

## Usage

This will let you activate or deactivate existing VLAN connections, managed by the network manager. You first need to create the VLANs with your preferred tool, such as `nm-connection-editor`. The status of each connections is refreshed only when you open the popup menu.

## Troubleshooting

If you encounter issues:

1. **Extension not appearing**: Try restarting GNOME Shell by pressing `Alt+F2`, typing `r`, and pressing Enter
2. **Permission errors**: Ensure the install script is executable (`chmod +x install.sh`)
3. **GNOME Shell restart issues**: Log out and log back in as a fallback

## License

[GPLv3](http://www.gnu.org/licenses/gpl-3.0.en.html)
