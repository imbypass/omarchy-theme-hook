#!/bin/bash

set -e

use_local=false
for arg in "$@"; do
    case "$arg" in
        --local)
            use_local=true
            ;;
        -h|--help)
            echo "Usage: install.sh [--local]"
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            echo "Usage: install.sh [--local]" >&2
            exit 1
            ;;
    esac
done

# Auto-detect local repository when executed from a checkout (not piped via curl | bash)
script_dir=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [[ -f "$script_dir/thctl" && -f "$script_dir/theme-set" && -d "$script_dir/theme-set.d" ]]; then
        use_local=true
    fi
fi

# Install prerequisites
if ! pacman -Qi "adw-gtk-theme" &>/dev/null; then
    gum style --border normal --border-foreground 6 --padding "1 2" \
    "\"adw-gtk-theme\" is required to theme GTK applications."

    if gum confirm "Would you like to install \"adw-gtk-theme\"?"; then
        sudo pacman -S adw-gtk-theme
    fi
fi

cloned_temp=false
if [[ "$use_local" == true ]]; then
    source_dir="${script_dir:-$PWD}"
    if [[ ! -f "$source_dir/thctl" || ! -f "$source_dir/theme-set" || ! -d "$source_dir/theme-set.d" ]]; then
        echo "Error: local repository files not found in $source_dir" >&2
        exit 1
    fi
    echo -e "Installing theme hook from local directory ($source_dir).."
else
    # Remove any old temp files
    rm -rf /tmp/theme-hook/

    # Clone the Omarchy theme hook repository
    echo -e "Downloading theme hook.."
    git clone https://github.com/imbypass/omarchy-theme-hook.git /tmp/theme-hook > /dev/null 2>&1
    source_dir="/tmp/theme-hook"
    cloned_temp=true
fi

# Remove any old update alias or legacy thctl location
rm -rf "$HOME/.local/share/omarchy/bin/theme-hook-update" "$HOME/.local/share/omarchy/bin/thctl" > /dev/null 2>&1 || true

# Install thctl into ~/.local/bin so it survives Omarchy 4+ upgrades and stays on PATH
mkdir -p "$HOME/.local/bin"
cp -f "$source_dir/thctl" "$HOME/.local/bin/thctl"
chmod +x "$HOME/.local/bin/thctl"

# Copy theme-set hook to Omarchy hooks directory
mkdir -p "$HOME/.config/omarchy/hooks"
cp -f "$source_dir/theme-set" "$HOME/.config/omarchy/hooks/theme-set"

# Remove legacy hooklettes from theme-set.d/ so Omarchy 4's omarchy-hook
# does not double-execute them without helper functions
if [[ -d "$HOME/.config/omarchy/hooks/theme-set.d" ]]; then
    for old_hook in "$source_dir/theme-set.d"/*; do
        rm -f "$HOME/.config/omarchy/hooks/theme-set.d/$(basename "$old_hook")"
    done
    rmdir "$HOME/.config/omarchy/hooks/theme-set.d" 2>/dev/null || true
fi

# Create theme hook directory and copy scripts
mkdir -p "$HOME/.config/omarchy/hooks/theme-hook.d/"
cp -f "$source_dir/theme-set.d"/* "$HOME/.config/omarchy/hooks/theme-hook.d/"

# Remove any cloned temp files
if [[ "$cloned_temp" == true ]]; then
    rm -rf /tmp/theme-hook
fi

# Update permissions
chmod +x "$HOME/.config/omarchy/hooks/theme-set"
chmod +x "$HOME/.config/omarchy/hooks/theme-hook.d"/*

# Update Omarchy theme
echo "Running theme hook.."
omarchy-hook theme-set

omarchy-show-done
