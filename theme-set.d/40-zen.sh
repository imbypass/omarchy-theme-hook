#!/bin/bash

source "${THEME_HOOK_LIB:-$HOME/.config/omarchy/hooks/theme-set.lib.sh}"

output_file="$omarchy_theme_dir/zen.css"

# Detect available Zen launcher command across variants
zen_cmd=""
for _c in zen-browser zen zen-bin zen-twilight zen-beta; do
    if command -v "$_c" >/dev/null 2>&1; then
        zen_cmd="$_c"
        break
    fi
done

if [[ -z "$zen_cmd" ]]; then
    skipped "Zen Browser"
fi

# Detect the actual process name (e.g., zen-bin)
zen_proc=""
for _p in zen-bin zen zen-twilight zen-beta zen-browser; do
    if pgrep -x "$_p" >/dev/null 2>&1; then
        zen_proc="$_p"
        break
    fi
done
[[ -z "$zen_proc" ]] && zen_proc="$zen_cmd"

# fallback in case colors aren't in the environment
if [[ -z "$primary_background" ]]; then
    _colors_file="$omarchy_theme_dir/colors.toml"
    _ec() { awk -v c="$1" '$1==c&&/=/{if(match($0,/#([0-9a-fA-F]{6})/)){print substr($0,RSTART+1,6);exit}}' "$_colors_file"; }
    primary_background=$(_ec "background"); primary_foreground=$(_ec "foreground")
    normal_white=$(_ec "color7");   bright_white=$(_ec "color15")
    normal_red=$(_ec "color1");     normal_yellow=$(_ec "color3");  bright_yellow=$(_ec "color11")
    normal_green=$(_ec "color2");   normal_cyan=$(_ec "color6")
    normal_blue=$(_ec "color4");    normal_magenta=$(_ec "color5"); bright_red=$(_ec "color9")
fi

find_default_profile() {
    local ini="$1/profiles.ini"
    local prof
    prof=$(awk '
        { sub(/\r$/, "") }
        /^\[Install/ { in_install=1; next }
        /^\[/ { in_install=0 }
        in_install && /^Default=/ { sub(/^Default=/, ""); print; exit }
    ' "$ini")
    if [[ -z "$prof" ]]; then
        prof=$(awk '
            { sub(/\r$/, "") }
            /^\[Profile/ { path=""; is_def=0; next }
            /^\[/ { path=""; is_def=0 }
            /^Path=/ { path=$0; sub(/^Path=/, "", path) }
            /^Default=1$/ { is_def=1 }
            is_def && path != "" { print path; exit }
        ' "$ini")
    fi
    printf '%s\n' "$prof"
}

resolve_zen_profile() {
    local candidate_roots=(
        "$HOME/.zen"
        "${XDG_CONFIG_HOME:-$HOME/.config}/zen"
        "$HOME/.var/app/app.zen_browser.zen/.zen"
        "$HOME/.var/app/app.zen_browser.zen/config/zen"
    )
    local first_valid=""
    local root rel prof

    for root in "${candidate_roots[@]}"; do
        [[ -f "$root/profiles.ini" ]] || continue
        rel=$(find_default_profile "$root")
        [[ -n "$rel" ]] || continue
        if [[ "$rel" == /* ]]; then
            prof="$rel"
        else
            prof="$root/$rel"
        fi
        [[ -d "$prof" ]] || continue

        # Prefer the profile currently in use if multiple roots exist
        if [[ -L "$prof/lock" ]]; then
            printf '%s\n' "$prof"
            return 0
        fi
        [[ -z "$first_valid" ]] && first_valid="$prof"
    done

    if [[ -n "$first_valid" ]]; then
        printf '%s\n' "$first_valid"
        return 0
    fi
    return 1
}

if ! default_profile=$(resolve_zen_profile); then
    skipped "Zen Browser profile"
fi

enable_userchrome() {
    local prefs_file="$default_profile/prefs.js"
    local pref_name="toolkit.legacyUserProfileCustomizations.stylesheets"
    if [[ -f "$prefs_file" ]] && grep -q "user_pref(\"$pref_name\"" "$prefs_file"; then
        if grep -q "user_pref(\"$pref_name\", false)" "$prefs_file"; then
            sed -i.bak "s/user_pref(\"$pref_name\", false);/user_pref(\"$pref_name\", true);/" "$prefs_file"
        fi
    else
        echo "user_pref(\"$pref_name\", true);" >> "$prefs_file"
    fi
}
enable_userchrome

mkdir -p "$default_profile/chrome"

cat > "$output_file" << EOF
:root {
--color00: #${primary_background};
--color01: #${primary_background};
--color02: #${primary_background};
--color03: #${normal_white};
--color04: #${bright_white};
--color05: #${primary_foreground};
--color06: #${bright_white};
--color07: #${bright_white};
--color08: #${normal_red};
--color09: #${normal_yellow};
--color0A: #${bright_yellow};
--color0B: #${normal_green};
--color0C: #${normal_cyan};
--color0D: #${normal_blue};
--color0E: #${normal_magenta};
--color0F: #${bright_red};
}
EOF
cp "$output_file" "$default_profile/chrome/colors.css"

if [[ ! -f "$default_profile/chrome/userChrome.css" ]]; then
cat > "$default_profile/chrome/userChrome.css" << EOF
@import url("./colors.css");

:root {
    --base00: var(--color00);
    --base01: color-mix(in srgb, var(--color00) 98%, white);
    --base02: color-mix(in srgb, var(--color00) 94%, white);
    --base03: var(--color03);
    --base04: var(--color04);
    --base05: var(--color05);
    --base06: var(--color06);
    --base07: var(--color07);
    --base08: var(--color08);
    --base09: var(--color09);
    --base0A: var(--color0A);
    --base0B: var(--color0B);
    --base0C: var(--color0C);
    --base0D: var(--color0D);
    --base0E: var(--color0E);
    --base0F: var(--color0F);
}

:root {
    --panel-separator-zap-gradient: linear-gradient(
        90deg,
        var(--base0E) 0%,
        var(--base0F) 52.08%,
        var(--base0A) 100%
    ) !important;
    --toolbarbutton-border-radius: 6px !important;
    --toolbarbutton-icon-fill: var(--base04) !important;
    --urlbarView-separator-color: var(--base01) !important;
    --urlbar-box-bgcolor: var(--base01) !important;
}

/* Tabs colors  */
#tabbrowser-tabs:not([movingtab])
    > #tabbrowser-arrowscrollbox
    > .tabbrowser-tab
    > .tab-stack
    > .tab-background[multiselected="true"],
#tabbrowser-tabs:not([movingtab])
    > #tabbrowser-arrowscrollbox
    > .tabbrowser-tab
    > .tab-stack
    > .tab-background[selected="true"] {
    background-image: none !important;
    background-color: var(--toolbar-bgcolor) !important;
}

/* Inactive tabs color */
#navigator-toolbox {
    background-color: var(--base00) !important;
}

/* Window colors  */
:root {
    --toolbar-bgcolor: var(--base01) !important;
    --tabs-border-color: var(--base01) !important;
    --lwt-sidebar-background-color: var(--base00) !important;
    --lwt-toolbar-field-focus: var(--base01) !important;
}

/* Sidebar color  */
#sidebar-box,
.sidebar-placesTree {
    background-color: var(--base00) !important;
}

.tab-background {
    border-radius: 6px !important;
    border: 0px solid rgba(0, 0, 0, 0) !important;
}
.tab-background[selected] {
    background-color: var(--base02) !important;
}

#tabbrowser-tabs {
    margin-left: 1px;
    margin-top: 3px;
    margin-bottom: 3px;
}

.tabbrowser-tab[last-visible-tab="true"] {
    border: 0px solid rgba(0, 0, 0, 0) !important;
}

toolbarbutton {
    border-radius: 6px !important;
}

/* Url Bar  */
#urlbar-input {
    accent-color: var(--base0D) !important;
}
#urlbar-input-container {
    background-color: var(--base01) !important;
    border: 0px solid rgba(0, 0, 0, 0) !important;
}

#urlbar[focused="true"] > #urlbar-background {
    box-shadow: none !important;
}

#urlbar-background {
    border-radius: 6px !important;
}

#navigator-toolbox {
    border: none !important;
}

.urlbarView-url {
    color: var(--base05) !important;
}

#star-button {
    --toolbarbutton-icon-fill-attention: var(--base0D) !important;
}

#vertical-tabs.customization-target {
    background-color: var(--base00) !important;
}
splitter#sidebar-tools-and-extensions-splitter {
    display: none !important;
}
.tools-and-extensions[aria-orientation="vertical"] {
    background-color: var(--base00) !important;
}
.tools-and-extensions.actions-list {
    background-color: var(--base00) !important;
}
#identity-box,
#trust-icon-container,
#tracking-protection-icon-container {
    fill: var(--base04) !important;
}

.logo-and-wordmark {
    display: none !important;
}
.search-inner-wrapper {
    margin-top: 10% !important;
}

.urlbar-input::placeholder,
.searchbar-textbox::placeholder {
    opacity: 1;
    color: var(--base03) !important;
}

.urlbar-input {
    color: var(--base05) !important;
}

:root {
    --arrowpanel-background: var(--base01) !important;
    --arrowpanel-border-color: var(--base00) !important;
    --color-accent-primary-active: var(--base0D) !important;
    --color-accent-primary-hover: var(--base0D) !important;
    --color-accent-primary: var(--base0D) !important;
    --focus-outline-color: var(--base00) !important;
    --icon-color-critical: var(--base08) !important;
    --icon-color-information: var(--base0D) !important;
    --icon-color-success: var(--base0B) !important;
    --icon-color-warning: var(--base0A) !important;
    --outline-color-error: var(--base08) !important;
    --tab-block-margin: 0 !important;
    --tab-border-radius: 0 !important;
    --text-color-error: var(--base08) !important;
    --toolbar-field-border-color: var(--base00) !important;
    --toolbar-field-focus-background-color: var(--base02) !important;
    --toolbar-field-focus-border-color: var(--base00) !important;
    --toolbarbutton-border-radius: 6px !important;
    --in-content-page-background: var(--base01) !important;
    --input-text-background-color: var(--base02) !important;
    --zen-main-browser-background: var(--base00) !important;
}
EOF
fi

if [[ ! -f "$default_profile/chrome/userContent.css" ]]; then
cat > "$default_profile/chrome/userContent.css" <<EOF
@import url("./colors.css");

:root {
    --base00: var(--color00);
    --base01: color-mix(in srgb, var(--color00) 98%, white);
    --base02: color-mix(in srgb, var(--color00) 94%, white);
    --base03: var(--color03);
    --base04: var(--color04);
    --base05: var(--color05);
    --base06: var(--color06);
    --base07: var(--color07);
    --base08: var(--color08);
    --base09: var(--color09);
    --base0A: var(--color0A);
    --base0B: var(--color0B);
    --base0C: var(--color0C);
    --base0D: var(--color0D);
    --base0E: var(--color0E);
    --base0F: var(--color0F);
}

:root {
    --color-accent-primary-active: var(--base0D) !important;
    --color-accent-primary-hover: var(--base0D) !important;
    --color-accent-primary: var(--base0D) !important;
    --focus-outline-color: var(--base00) !important;
    --icon-color-critical: var(--base08) !important;
    --icon-color-information: var(--base0D) !important;
    --icon-color-success: var(--base0B) !important;
    --icon-color-warning: var(--base0A) !important;
    --in-content-page-background: var(--base00) !important;
    --input-text-background-color: var(--base02) !important;
    --newtab-background-color-secondary: var(--base02) !important;
    --newtab-background-color: var(--base01) !important;
    --newtab-text-primary-color: var(--base05) !important;
    --newtab-text-secondary-text: var(--base04) !important;
    --newtab-wallpaper-color: var(--base01) !important;
    --outline-color-error: var(--base08) !important;
    --tab-block-margin: 0 !important;
    --tab-border-radius: 0 !important;
    --text-color-error: var(--base08) !important;
    --toolbar-field-border-color: var(--base00) !important;
    --toolbar-field-border-color: var(--base01) !important;
    --toolbar-field-focus-background-color: var(--base02) !important;
    --toolbar-field-focus-border-color: var(--base01) !important;
    --toolbarbutton-border-radius: 6px !important;
    --zen-main-browser-background: var(--base00) !important;
}

body {
    border: none;
}

.logo-and-wordmark {
    display: none !important;
}
.search-inner-wrapper {
    margin-top: 10% !important;
}
EOF
fi

require_restart "$zen_proc"
success "Zen Browser theme updated!"
exit 0
