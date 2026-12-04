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

# Remove Thunderbird theme
for tb_root in "$HOME/.thunderbird" "${XDG_CONFIG_HOME:-$HOME/.config}/thunderbird" "$HOME/.var/app/org.mozilla.Thunderbird/.thunderbird" "$HOME/.var/app/org.mozilla.Thunderbird/config/thunderbird"; do
    [[ -d "$tb_root" ]] || continue
    for tb_chrome in "$tb_root"/*/chrome; do
        [[ -d "$tb_chrome" ]] || continue
        rm -f "$tb_chrome/colors.css"
        tb_css="$tb_chrome/userChrome.css"
        if [[ -f "$tb_css" ]] && grep -qF "/* omarchy-theme-hook:start */" "$tb_css"; then
            tmp_file=$(mktemp)
            awk '
                $0 == "/* omarchy-theme-hook:start */" { skip=1; next }
                $0 == "/* omarchy-theme-hook:end */" { skip=0; next }
                !skip {
                    if (!seen && /^[[:space:]]*$/) next
                    seen=1
                    print
                }
            ' "$tb_css" > "$tmp_file"
            if [[ -s "$tmp_file" ]]; then
                mv "$tmp_file" "$tb_css"
            else
                rm -f "$tmp_file" "$tb_css"
            fi
        fi
    done
done

# Remove Vicinae theme
if command -v vicinae >/dev/null 2>&1; then
    vicinae theme set vicinae-dark > /dev/null 2>&1
fi

echo "Uninstalled theme hook!"

omarchy-show-done
