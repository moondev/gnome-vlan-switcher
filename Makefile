# GNOME VLAN Switcher Extension Makefile

.PHONY: help install uninstall clean check-version

# Extension details
EXTENSION_UUID = vlan-switcher@darcato.github.io
USER_EXTENSIONS_DIR = $(HOME)/.local/share/gnome-shell/extensions
EXTENSION_DIR = $(USER_EXTENSIONS_DIR)/$(EXTENSION_UUID)

help: ## Show this help message
	@echo "GNOME VLAN Switcher Extension - Available targets:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-15s\033[0m %s\n", $$1, $$2}'
	@echo ""

check-version: ## Check GNOME Shell version
	@echo "Checking GNOME Shell version..."
	@gnome-shell --version || echo "GNOME Shell not found"

install: check-version ## Install the extension
	@echo "Installing extension..."
	@mkdir -p $(USER_EXTENSIONS_DIR)
	@rm -rf $(EXTENSION_DIR)
	@cp -r . $(EXTENSION_DIR)
	@chmod -R 755 $(EXTENSION_DIR)
	@echo "Extension installed to $(EXTENSION_DIR)"
	@echo "Please enable it through GNOME Extensions app or run: make enable"

uninstall: ## Remove the extension
	@echo "Uninstalling extension..."
	@rm -rf $(EXTENSION_DIR)
	@echo "Extension removed from $(EXTENSION_DIR)"
	@echo "Please disable it through GNOME Extensions app or run: make disable"

enable: ## Enable the extension
	@echo "Enabling extension..."
	@gsettings set org.gnome.shell enabled-extensions "$(shell gsettings get org.gnome.shell enabled-extensions | sed 's/]/, '\''$(EXTENSION_UUID)'\''\]/' | sed 's/@as \[\]/['\''$(EXTENSION_UUID)'\''\]/')"
	@echo "Extension enabled"

disable: ## Disable the extension
	@echo "Disabling extension..."
	@gsettings set org.gnome.shell enabled-extensions "$(shell gsettings get org.gnome.shell enabled-extensions | sed 's/, '\''$(EXTENSION_UUID)'\''//' | sed 's/'\''$(EXTENSION_UUID)'\''//' | sed 's/\[, \]/@as []/' | sed 's/\[, \]/@as []/')"
	@echo "Extension disabled"

status: ## Check extension status
	@echo "Extension status:"
	@echo "  UUID: $(EXTENSION_UUID)"
	@echo "  Directory: $(EXTENSION_DIR)"
	@if [ -d "$(EXTENSION_DIR)" ]; then echo "  Installed: Yes"; else echo "  Installed: No"; fi
	@if gsettings get org.gnome.shell enabled-extensions | grep -q "$(EXTENSION_UUID)"; then echo "  Enabled: Yes"; else echo "  Enabled: No"; fi

clean: ## Clean build artifacts (none for this extension)
	@echo "No build artifacts to clean"

restart-shell: ## Restart GNOME Shell (if possible)
	@echo "Attempting to restart GNOME Shell..."
	@if command -v busctl >/dev/null 2>&1; then \
		busctl call --user org.gnome.Shell /org/gnome/Shell org.gnome.Shell Eval s 'Meta.restart("Restarting…")' >/dev/null 2>&1 && echo "GNOME Shell restart initiated" || echo "Failed to restart via D-Bus"; \
	else \
		echo "busctl not found, please restart GNOME Shell manually"; \
	fi

full-install: install enable restart-shell ## Complete installation with restart
	@echo "Full installation complete!"

full-uninstall: disable uninstall ## Complete uninstallation
	@echo "Full uninstallation complete!"
