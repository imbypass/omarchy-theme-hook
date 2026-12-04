#!/bin/bash

output_file="$HOME/.config/omarchy/current/theme/ferdium.css"
marker_start="/* omarchy-theme-hook:start */"
marker_end="/* omarchy-theme-hook:end */"

# Detect Ferdium installations (native/AUR/AppImage and Flatpak)
ferdium_dirs=()
xdg_ferdium_dir="${XDG_CONFIG_HOME:-$HOME/.config}/Ferdium"
flatpak_ferdium_dir="$HOME/.var/app/org.ferdium.Ferdium/config/Ferdium"

if [[ -d "$xdg_ferdium_dir" ]] || command -v ferdium >/dev/null 2>&1 || command -v ferdium-bin >/dev/null 2>&1; then
    ferdium_dirs+=("$xdg_ferdium_dir")
fi

if [[ -d "$flatpak_ferdium_dir" ]] || [[ -d "$HOME/.var/app/org.ferdium.Ferdium" ]] || { command -v flatpak >/dev/null 2>&1 && flatpak info org.ferdium.Ferdium >/dev/null 2>&1; }; then
    ferdium_dirs+=("$flatpak_ferdium_dir")
fi

if [[ ${#ferdium_dirs[@]} -eq 0 ]]; then
    skipped "Ferdium"
fi

mkdir -p "$(dirname "$output_file")"

cat > "$output_file" << EOF
:root {
    --omarchy-bg: #${primary_background};
    --omarchy-bg-alt: color-mix(in srgb, #${primary_background} 92%, #${primary_foreground});
    --omarchy-bg-hover: color-mix(in srgb, #${primary_background} 85%, #${primary_foreground});
    --omarchy-bg-active: color-mix(in srgb, #${primary_background} 78%, #${primary_foreground});
    --omarchy-fg: #${primary_foreground};
    --omarchy-fg-muted: color-mix(in srgb, #${primary_foreground} 65%, #${primary_background});
    --omarchy-border: color-mix(in srgb, #${primary_background} 80%, #${primary_foreground});
    --omarchy-accent: #${normal_blue};
    --omarchy-accent-hover: #${bright_blue};
    --omarchy-accent-fg: #${primary_background};
    --omarchy-danger: #${normal_red};
    --omarchy-warning: #${normal_yellow};
    --omarchy-success: #${normal_green};
    --omarchy-info: #${normal_cyan};
}

/* Main application shell & service container */
body,
.app,
.theme__dark .app,
.app .app__service,
.theme__dark .app .app__service {
    background: var(--omarchy-bg);
    color: var(--omarchy-fg);
}

.services,
.theme__dark .services {
    --service-webview-corner-color: var(--omarchy-bg);
    background: var(--omarchy-bg);
}

.services .services__webview-wrapper,
.theme__dark .services .services__webview-wrapper,
.services .services__no-service,
.theme__dark .services .services__no-service,
.services .services__info-layer,
.theme__dark .services .services__info-layer {
    background: var(--omarchy-bg);
    color: var(--omarchy-fg);
}

.services .services__no-service h1,
.theme__dark .services .services__no-service h1,
.services .services__info-layer h1,
.theme__dark .services .services__info-layer h1,
.app-loader .app-loader__title,
.theme__dark .app-loader .app-loader__title {
    color: var(--omarchy-fg);
}

/* Sidebar */
.sidebar,
.theme__dark .app .sidebar {
    background: var(--omarchy-bg);
    color: var(--omarchy-fg);
}

.sidebar .sidebar__add-service,
.theme__dark .app .sidebar .sidebar__add-service {
    background: var(--omarchy-bg-alt);
    color: var(--omarchy-fg-muted);
}

.sidebar .sidebar__button,
.theme__dark .app .sidebar .sidebar__button {
    color: var(--omarchy-fg-muted);
}

.sidebar .sidebar__button:hover,
.sidebar .sidebar__button:active,
.theme__dark .app .sidebar .sidebar__button:hover,
.theme__dark .app .sidebar .sidebar__button:active {
    color: var(--omarchy-fg);
}

.sidebar .sidebar__button.is-muted,
.sidebar .sidebar__button.is-active,
.theme__dark .app .sidebar .sidebar__button.is-muted,
.theme__dark .app .sidebar .sidebar__button.is-active {
    color: var(--omarchy-accent);
}

.theme__dark .app .sidebar .sidebar__button:first-of-type,
.theme__dark .app .sidebar .sidebar__button--workspaces.is-active {
    box-shadow: -4px 0px 4px 0px var(--omarchy-bg);
}

/* Service tabs & badges */
.tab-item,
.theme__dark .tab-item {
    color: var(--omarchy-fg);
}

.tab-item:hover,
.theme__dark .tab-item:hover {
    background: var(--omarchy-bg-hover);
}

.tab-item.is-active,
.theme__dark .tab-item.is-active {
    background: var(--omarchy-bg-active);
    border-color: var(--omarchy-border);
}

.tab-item .tab-item__message-count {
    background: var(--omarchy-danger);
    color: var(--omarchy-accent-fg);
}

.tab-item .tab-item__message-count.is-indirect {
    background: var(--omarchy-info);
    color: var(--omarchy-accent-fg);
}

.tab-item .tab-item__message-count.hibernating {
    background: var(--omarchy-fg-muted);
}

.tab-item .tab-item__info-badge,
.tab-item .tab-item__shortcut-index {
    background: var(--omarchy-bg-alt);
    color: var(--omarchy-fg);
}

/* Title bar & menus */
#electron-app-title-bar,
.theme__dark #electron-app-title-bar {
    background: var(--omarchy-bg);
    color: var(--omarchy-fg);
}

#electron-app-title-bar .toolbar-dropdown.open > .toolbar-button > button,
.theme__dark #electron-app-title-bar .toolbar-dropdown.open > .toolbar-button > button {
    background: var(--omarchy-bg-active);
    color: var(--omarchy-fg);
}

#electron-app-title-bar .toolbar-dropdown:not(.open) > .toolbar-button > button:hover,
.theme__dark #electron-app-title-bar .toolbar-dropdown:not(.open) > .toolbar-button > button:hover {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

#electron-app-title-bar #app-menu-bar #foldout-container .foldout,
.theme__dark #electron-app-title-bar #app-menu-bar #foldout-container .foldout {
    color: var(--omarchy-fg);
}

#electron-app-title-bar #app-menu-bar #foldout-container .foldout .menu-pane,
.theme__dark #electron-app-title-bar #app-menu-bar #foldout-container .foldout .menu-pane,
.theme__dark #electron-app-title-bar .list .ReactVirtualized__Grid {
    background: var(--omarchy-bg-alt);
}

#electron-app-title-bar .list-item.selected .menu-item,
#electron-app-title-bar .list-item.selected:focus .menu-item {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

/* Settings modal & navigation */
.settings .settings__main,
.theme__dark .settings .settings__main {
    background: var(--omarchy-bg);
    color: var(--omarchy-fg);
}

.settings .settings__header,
.settings .settings__close {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

.settings .settings__header .mdi,
.theme__dark .settings .settings__header .mdi,
.settings .settings__close,
.theme__dark .settings .settings__close {
    color: var(--omarchy-accent-fg);
}

.settings .settings__close:hover,
.theme__dark .settings .settings__close:hover {
    background: var(--omarchy-accent-hover);
}

.settings .settings__header .separator {
    border-right-color: var(--omarchy-accent);
}

.settings .settings__controls,
.theme__dark .settings .settings__controls,
.settings .account .account__box,
.theme__dark .settings .account .account__box {
    background: var(--omarchy-bg-alt);
}

.settings .settings__body::-webkit-scrollbar-thumb,
.theme__dark .settings .settings__body::-webkit-scrollbar-thumb {
    background: var(--omarchy-border);
}

.settings-navigation,
.theme__dark .settings-navigation {
    background: var(--omarchy-bg-alt);
    border-right-color: var(--omarchy-border);
}

.settings-navigation .settings-navigation__link,
.theme__dark .settings-navigation .settings-navigation__link {
    color: var(--omarchy-fg);
    border-bottom-color: var(--omarchy-border);
}

.settings-navigation .settings-navigation__link:hover,
.theme__dark .settings-navigation .settings-navigation__link:hover {
    background: var(--omarchy-bg-hover);
}

.settings-navigation .settings-navigation__link.is-active,
.theme__dark .settings-navigation .settings-navigation__link.is-active {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

.settings-navigation .settings-navigation__link .badge,
.theme__dark .settings-navigation .settings-navigation__link .badge {
    background: var(--omarchy-bg-active);
    color: var(--omarchy-fg);
}

.settings-navigation .settings-navigation__link.is-active .badge,
.theme__dark .settings-navigation .settings-navigation__link.is-active .badge {
    background: var(--omarchy-accent-fg);
    color: var(--omarchy-accent);
}

/* Forms, buttons, badges & status bar */
.franz-form .franz-form__label,
.theme__dark .franz-form .franz-form__label {
    color: var(--omarchy-fg);
}

.franz-form .franz-form__input-wrapper,
.theme__dark .franz-form .franz-form__input-wrapper {
    background: var(--omarchy-bg-alt);
    border-color: var(--omarchy-border);
}

.franz-form .franz-form__input,
.theme__dark .franz-form .franz-form__input {
    color: var(--omarchy-fg);
}

.franz-form .franz-form__input::placeholder,
.theme__dark .franz-form .franz-form__input::placeholder {
    color: var(--omarchy-fg-muted);
}

.franz-form__button,
.theme__dark .franz-form__button,
.ferdium__fab {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

.franz-form__button:hover,
.theme__dark .franz-form__button:hover {
    background: var(--omarchy-accent-hover);
}

.franz-form__button.franz-form__button--secondary,
.theme__dark .franz-form__button.franz-form__button--secondary {
    background: var(--omarchy-bg-active);
    color: var(--omarchy-fg);
}

.franz-form__button.franz-form__button--danger,
.theme__dark .franz-form__button.franz-form__button--danger {
    background: var(--omarchy-danger);
    color: var(--omarchy-accent-fg);
}

.franz-form__button.franz-form__button--warning,
.theme__dark .franz-form__button.franz-form__button--warning {
    background: var(--omarchy-warning);
    color: var(--omarchy-accent-fg);
}

.franz-form .franz-form__toggle-wrapper .franz-form__toggle.is-active .franz-form__toggle-button {
    background: var(--omarchy-accent);
}

.badge.badge--primary,
.theme__dark .badge.badge--primary,
.info-bar,
.info-bar.info-bar--primary,
.infobox.infobox--primary {
    background: var(--omarchy-accent);
    color: var(--omarchy-accent-fg);
}

a.link,
button.link {
    color: var(--omarchy-accent);
}

.status-bar-target-url {
    background: var(--omarchy-bg-alt);
    color: var(--omarchy-fg);
}
EOF

apply_custom_css() {
    local target_file="$1"
    local tmp_file
    tmp_file=$(mktemp)

    if [[ -f "$target_file" ]]; then
        awk -v start="$marker_start" -v end="$marker_end" '
            $0 == start { skip=1; next }
            $0 == end { skip=0; next }
            !skip {
                if (!seen && /^[[:space:]]*$/) next
                seen=1
                print
            }
        ' "$target_file" > "$tmp_file"
    fi

    {
        printf '%s\n' "$marker_start"
        cat "$output_file"
        printf '%s\n' "$marker_end"
        if [[ -s "$tmp_file" ]]; then
            printf '\n'
            cat "$tmp_file"
        fi
    } > "${tmp_file}.merged"

    mv "${tmp_file}.merged" "$target_file"
    rm -f "$tmp_file"
}

for ferdium_dir in "${ferdium_dirs[@]}"; do
    mkdir -p "$ferdium_dir/config"
    apply_custom_css "$ferdium_dir/config/custom.css"
done

require_restart "ferdium"
success "Ferdium theme updated!"
exit 0
