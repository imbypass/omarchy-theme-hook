#! /bin/bash

set -e

# Install prerequisites
if ! pacman -Qi "adw-gtk-theme" &>/dev/null; then
    gum style --border normal --border-foreground 6 --padding "1 2" \
    "\"adw-gtk-theme\" is required to theme GTK applications."

    if gum confirm "Would you like to install \"adw-gtk-theme\"?"; then
        sudo pacman -S adw-gtk-theme
    fi
fi

tmp_clone_dir=$(mktemp -d)
cleanup() {
    if [[ -n "$tmp_clone_dir" && -d "$tmp_clone_dir" ]]; then
        rm -rf "$tmp_clone_dir"
    fi
}
trap cleanup EXIT

# Clone the Omarchy theme hook repository
echo -e "Downloading theme hook.."
git clone --depth 1 https://github.com/imbypass/omarchy-theme-hook.git "$tmp_clone_dir" > /dev/null 2>&1

# Remove any old update alias
rm -rf "$HOME/.local/share/omarchy/bin/theme-hook-update" > /dev/null 2>&1

# Create a theme control alias
mv -f "$tmp_clone_dir/thctl" "$HOME/.local/share/omarchy/bin/thctl"
chmod +x "$HOME/.local/share/omarchy/bin/thctl"

# Copy theme-set hook to Omarchy hooks directory
mv -f "$tmp_clone_dir/theme-set" "$HOME/.config/omarchy/hooks/"

# Create theme hook directory and copy scripts and helper libraries
mkdir -p "$HOME/.config/omarchy/hooks/theme-set.d/"
mv -f "$tmp_clone_dir/theme-set.d"/* "$HOME/.config/omarchy/hooks/theme-set.d/"

# Update permissions (only *.sh hooklettes should be executable)
chmod +x "$HOME/.config/omarchy/hooks/theme-set"
chmod +x "$HOME/.config/omarchy/hooks/theme-set.d"/*.sh

# Update Omarchy theme
echo "Running theme hook.."
omarchy-hook theme-set

omarchy-show-done
