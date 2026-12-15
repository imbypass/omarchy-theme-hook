#!/bin/bash

source "${THEME_HOOK_LIB:-$HOME/.config/omarchy/hooks/theme-set.lib.sh}"

output_file="$omarchy_theme_dir/steam.css"

if ! command -v steam >/dev/null 2>&1; then
    skipped "Steam"
fi

if ! command -v python >/dev/null 2>&1; then
    skipped "Python 3"
fi

# Determine dark/light mode from primary background luminance
bg_lum=$(( 16#${primary_background:0:2} + 16#${primary_background:2:2} + 16#${primary_background:4:2} ))
if (( bg_lum > 382 )); then
    adw_color_scheme="light"
    adw_card_bg="rgba(0, 0, 0, 0.06)"
    adw_shade="rgba(0, 0, 0, 0.07)"
    adw_headerbar_shade="rgba(0, 0, 0, 0.12)"
    adw_headerbar_darker_shade="rgba(0, 0, 0, 0.12)"
else
    adw_color_scheme="dark"
    adw_card_bg="rgba(255, 255, 255, 0.08)"
    adw_shade="rgba(0, 0, 0, 0.36)"
    adw_headerbar_shade="rgba(0, 0, 0, 0.36)"
    adw_headerbar_darker_shade="rgba(0, 0, 0, 0.9)"
fi

adwaita_location="$HOME/.local/share/steam-adwaita"

if [[ ! -d "$adwaita_location" ]]; then
    git clone https://github.com/tkashkin/Adwaita-for-Steam "$adwaita_location" > /dev/null 2>&1
fi

if [[ ! -d "$adwaita_location" ]]; then
    warning "Steam theme installation failed!"
    exit 1
fi

mkdir -p "$adwaita_location/adwaita/colorthemes/omarchy"

if [[ -d "$adwaita_location/scripts/installer" ]]; then
    # Adwaita-for-Steam v4+ CSS variables
    cat > "$output_file" << EOF
:root {
    --adw-color-scheme: ${adw_color_scheme} !important;

    /* Accent */
    --adw-accent-bg-light: #${normal_blue} !important;
    --adw-accent-bg-dark: #${normal_blue} !important;
    --adw-accent-fg: #${primary_background} !important;

    /* Destructive */
    --adw-destructive-bg-light: #${normal_red} !important;
    --adw-destructive-bg-dark: #${normal_red} !important;
    --adw-destructive-fg: #${primary_background} !important;

    /* Success / Warning / Error */
    --adw-success-bg-light: #${normal_green} !important;
    --adw-success-bg-dark: #${normal_green} !important;
    --adw-success-fg: #${primary_background} !important;

    --adw-warning-bg-light: #${bright_yellow} !important;
    --adw-warning-bg-dark: #${bright_yellow} !important;
    --adw-warning-fg: #${primary_background} !important;

    --adw-error-bg-light: #${normal_red} !important;
    --adw-error-bg-dark: #${normal_red} !important;
    --adw-error-fg: #${primary_background} !important;

    /* Window & Views */
    --adw-window-bg: #${primary_background} !important;
    --adw-window-fg: #${primary_foreground} !important;

    --adw-view-bg: #${primary_background} !important;
    --adw-view-fg: #${primary_foreground} !important;

    /* Headerbar */
    --adw-headerbar-bg: #${primary_background} !important;
    --adw-headerbar-fg: #${primary_foreground} !important;
    --adw-headerbar-backdrop: #${primary_background} !important;
    --adw-headerbar-border: #${bright_black} !important;
    --adw-headerbar-shade: ${adw_headerbar_shade} !important;
    --adw-headerbar-darker-shade: ${adw_headerbar_darker_shade} !important;

    /* Sidebars */
    --adw-sidebar-bg: #${primary_background} !important;
    --adw-sidebar-fg: #${primary_foreground} !important;
    --adw-sidebar-backdrop: #${primary_background} !important;
    --adw-sidebar-shade: ${adw_shade} !important;

    --adw-secondary-sidebar-bg: #${primary_background} !important;
    --adw-secondary-sidebar-fg: #${primary_foreground} !important;
    --adw-secondary-sidebar-backdrop: #${primary_background} !important;
    --adw-secondary-sidebar-border: ${adw_shade} !important;
    --adw-secondary-sidebar-shade: ${adw_shade} !important;

    /* Cards, Dialogs, Popovers, Thumbnails */
    --adw-card-bg: ${adw_card_bg} !important;
    --adw-card-fg: #${primary_foreground} !important;
    --adw-card-shade: ${adw_shade} !important;

    --adw-dialog-bg: #${primary_background} !important;
    --adw-dialog-fg: #${primary_foreground} !important;

    --adw-popover-bg: #${primary_background} !important;
    --adw-popover-fg: #${primary_foreground} !important;
    --adw-popover-shade: ${adw_shade} !important;

    --adw-thumbnail-bg: #${primary_background} !important;
    --adw-thumbnail-fg: #${primary_foreground} !important;

    --adw-shade: ${adw_shade} !important;
    --adw-banner: #${bright_black} !important;

    /* User status & named accents */
    --adw-user-offline: #${bright_black} !important;
    --adw-user-online: #${normal_blue} !important;
    --adw-user-ingame: #${normal_green} !important;

    --adw-accent-blue: #${normal_blue} !important;
    --adw-accent-teal: #${normal_cyan} !important;
    --adw-accent-green: #${normal_green} !important;
    --adw-accent-yellow: #${normal_yellow} !important;
    --adw-accent-orange: #${bright_yellow} !important;
    --adw-accent-red: #${normal_red} !important;
    --adw-accent-pink: #${normal_magenta} !important;
    --adw-accent-purple: #${bright_magenta} !important;
    --adw-accent-slate: #${bright_black} !important;
}
EOF

    cp -p -f "$output_file" "$adwaita_location/adwaita/colorthemes/omarchy/omarchy.css"

    if ! (cd "$adwaita_location" && ./install.py \
        --color-theme omarchy \
        --accent-color theme \
        --color-scheme "$adw_color_scheme" \
        --extras library/hide-whats-new > /dev/null 2>&1); then
        warning "Steam theme installation failed!"
        exit 1
    fi
else
    # Legacy Adwaita-for-Steam v3 fallback
    cat > "$output_file" << EOF
:root {
    --adw-accent-bg-rgb: ${rgb_normal_blue} !important;
    --adw-accent-fg-rgb: ${rgb_primary_background} !important;
    --adw-accent-rgb: ${rgb_normal_blue} !important;

    --adw-destructive-bg-rgb: ${rgb_normal_red} !important;
    --adw-destructive-fg-rgb: ${rgb_primary_background} !important;
    --adw-destructive-rgb: ${rgb_normal_red} !important;

    --adw-success-bg-rgb: ${rgb_normal_green} !important;
    --adw-success-fg-rgb: ${rgb_primary_background} !important;
    --adw-success-rgb: ${rgb_normal_green} !important;

    --adw-warning-bg-rgb: ${rgb_bright_yellow} !important;
    --adw-warning-fg-rgb: ${rgb_primary_background} !important;
    --adw-warning-fg-a: 0.8 !important;
    --adw-warning-rgb: ${rgb_bright_yellow} !important;

    --adw-error-bg-rgb: ${rgb_normal_red} !important;
    --adw-error-fg-rgb: ${rgb_primary_background} !important;
    --adw-error-rgb: ${rgb_normal_red} !important;

    --adw-window-bg-rgb: ${rgb_primary_background} !important;
    --adw-window-fg-rgb: ${rgb_primary_foreground} !important;

    --adw-view-bg-rgb: ${rgb_normal_black} !important;
    --adw-view-fg-rgb: ${rgb_primary_foreground} !important;

    --adw-headerbar-bg-rgb: ${rgb_primary_background} !important;
    --adw-headerbar-fg-rgb: ${rgb_primary_foreground} !important;
    --adw-headerbar-border-rgb: ${rgb_bright_black} !important;
    --adw-headerbar-backdrop-rgb: ${rgb_normal_black} !important;
    --adw-headerbar-shade-rgb: 0, 0, 0 !important;
    --adw-headerbar-shade-a: 0.36 !important;
    --adw-headerbar-darker-shade-rgb: 0, 0, 0 !important;
    --adw-headerbar-darker-shade-a: 0.9 !important;

    --adw-sidebar-bg-rgb: ${rgb_primary_background} !important;
    --adw-sidebar-fg-rgb: ${rgb_primary_foreground} !important;
    --adw-sidebar-backdrop-rgb: ${rgb_bright_black} !important;
    --adw-sidebar-shade-rgb: 0, 0, 0 !important;
    --adw-sidebar-shade-a: 0.36 !important;
    --adw-secondary-sidebar-bg-rgb: ${rgb_primary_background} !important;
    --adw-secondary-sidebar-fg-rgb: ${rgb_primary_foreground} !important;
    --adw-secondary-sidebar-backdrop-rgb: ${rgb_bright_black} !important;
    --adw-secondary-sidebar-shade-rgb: 0, 0, 0 !important;
    --adw-secondary-sidebar-shade-a: 0.36 !important;

    --adw-card-bg-rgb: 255, 255, 255 !important;
    --adw-card-bg-a: 0.08 !important;
    --adw-card-fg-rgb: ${rgb_primary_foreground} !important;
    --adw-card-shade-rgb: 0, 0, 0 !important;
    --adw-card-shade-a: 0.36 !important;

    --adw-dialog-bg-rgb: ${rgb_primary_background} !important;
    --adw-dialog-fg-rgb: ${rgb_primary_foreground} !important;

    --adw-popover-bg-rgb: ${rgb_primary_background} !important;
    --adw-popover-fg-rgb: ${rgb_primary_foreground} !important;
    --adw-popover-shade-rgb: 0, 0, 0 !important;
    --adw-popover-shade-a: 0.36 !important;

    --adw-thumbnail-bg-rgb: ${rgb_primary_background} !important;

    --adw-shade-rgb: 0, 0, 0 !important;
    --adw-shade-a: 0.36 !important;
}
EOF

    if grep -q '"cantarell"' "$adwaita_location/install.py" && ! grep -q "omarchy" "$adwaita_location/install.py"; then
        sed -i.bak 's/\("cantarell"\)/\1, "omarchy"/' "$adwaita_location/install.py"
    fi

    cp -p -f "$output_file" "$adwaita_location/adwaita/colorthemes/omarchy/omarchy.css"

    if ! (cd "$adwaita_location" && ./install.py \
        --color-theme omarchy \
        --extras library/hide_whats_new > /dev/null 2>&1); then
        warning "Steam theme installation failed!"
        exit 1
    fi
fi

require_restart "steam"
success "Steam theme updated!"
exit 0
