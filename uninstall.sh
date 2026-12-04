#! /bin/bash

set -e

omarchy-show-logo

echo "Uninstalling theme hook.."

rm -rf /tmp/theme-hook/
rm -rf $HOME/.local/share/omarchy/bin/thctl
rm -rf $HOME/.config/omarchy/hooks/theme-set.d/
rm -rf $HOME/.config/omarchy/hooks/theme-set

echo "Attempting to unapply theme hook.."

# Remove Steam theme
if command -v python >/dev/null 2>&1; then
    cd $HOME/.local/share/steam-adwaita && ./install.py --uninstall > /dev/null 2>&1
fi

# Remove Spotify theme
if command -v spicetify >/dev/null 2>&1; then
    spicetify restore > /dev/null 2>&1
fi

# Remove GTK theme
gsettings set org.gnome.desktop.interface gtk-theme Adwaita > /dev/null 2>&1

# Remove Qutebrowser theme
if command -v qutebrowser >/dev/null 2>&1; then
    rm -rf "$HOME/.config/qutebrowser/omarchy"
    config_file="$HOME/.config/qutebrowser/config.py"
    if [[ -f "$config_file" ]]; then
        sed -i '/import omarchy\.draw/d' "$config_file"
        sed -i '/omarchy\.draw\.apply(c)/d' "$config_file"
    fi
fi

# Remove Ferdium theme
for ferdium_css in "${XDG_CONFIG_HOME:-$HOME/.config}/Ferdium/config/custom.css" "$HOME/.var/app/org.ferdium.Ferdium/config/Ferdium/config/custom.css"; do
    if [[ -f "$ferdium_css" ]] && grep -qF "/* omarchy-theme-hook:start */" "$ferdium_css"; then
        tmp_file=$(mktemp)
        awk '
            $0 == "/* omarchy-theme-hook:start */" { skip=1; next }
            $0 == "/* omarchy-theme-hook:end */" { skip=0; next }
            !skip {
                if (!seen && /^[[:space:]]*$/) next
                seen=1
                print
            }
        ' "$ferdium_css" > "$tmp_file"
        if [[ -s "$tmp_file" ]]; then
            mv "$tmp_file" "$ferdium_css"
        else
            rm -f "$tmp_file" "$ferdium_css"
        fi
    fi
done

# Remove Vicinae theme
if command -v vicinae >/dev/null 2>&1; then
    vicinae theme set vicinae-dark > /dev/null 2>&1
fi

echo "Uninstalled theme hook!"

omarchy-show-done
