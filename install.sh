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

# Remove any old temp files
rm -rf /tmp/theme-hook/

# Clone the Omarchy theme hook repository
echo -e "Downloading theme hook.."
git clone https://github.com/imbypass/omarchy-theme-hook.git /tmp/theme-hook > /dev/null 2>&1

# Remove any old update alias
rm -rf $HOME/.local/share/omarchy/bin/theme-hook-update > /dev/null 2>&1

# Create a theme control alias
mv -f /tmp/theme-hook/thctl $HOME/.local/share/omarchy/bin/thctl
chmod +x $HOME/.local/share/omarchy/bin/thctl

# Copy theme-set hook to Omarchy hooks directory
mv -f /tmp/theme-hook/theme-set $HOME/.config/omarchy/hooks/

# Record any currently disabled hooklettes so updates preserve their state
hooks_dir="$HOME/.config/omarchy/hooks/theme-set.d"
declare -A disabled_hooks=()
if [[ -d "$hooks_dir" ]]; then
    for existing_hook in "$hooks_dir"/*.sh; do
        [[ -f "$existing_hook" ]] || continue
        if [[ ! -x "$existing_hook" ]]; then
            hook_name=$(basename "$existing_hook" .sh)
            hook_name=${hook_name#*-}
            disabled_hooks["$hook_name"]=1
        fi
    done
fi

# Create theme hook directory and copy scripts
mkdir -p "$hooks_dir"
mv -f /tmp/theme-hook/theme-set.d/* "$hooks_dir/"

# Remove any new temp files
rm -rf /tmp/theme-hook

# Update permissions, keeping previously disabled hooklettes disabled
chmod +x "$HOME/.config/omarchy/hooks/theme-set"
chmod +x "$hooks_dir"/*
if (( ${#disabled_hooks[@]} > 0 )); then
    for installed_hook in "$hooks_dir"/*.sh; do
        [[ -f "$installed_hook" ]] || continue
        hook_name=$(basename "$installed_hook" .sh)
        hook_name=${hook_name#*-}
        if [[ -n "${disabled_hooks[$hook_name]:-}" ]]; then
            chmod -x "$installed_hook"
        fi
    done
fi

# Update Omarchy theme
echo "Running theme hook.."
omarchy-hook theme-set

omarchy-show-done
