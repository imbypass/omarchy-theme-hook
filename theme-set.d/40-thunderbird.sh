#!/bin/bash

theme_dir="${omarchy_theme_dir:-$HOME/.config/omarchy/current/theme}"
output_file="$theme_dir/thunderbird.css"
marker_start="/* omarchy-theme-hook:start */"
marker_end="/* omarchy-theme-hook:end */"

# Detect Thunderbird installations (native/AUR and Flatpak)
tb_cmd=""
for _c in thunderbird thunderbird-beta thunderbird-bin; do
    if command -v "$_c" >/dev/null 2>&1; then
        tb_cmd="$_c"
        break
    fi
done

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

resolve_thunderbird_profiles() {
    local candidate_roots=(
        "$HOME/.thunderbird"
        "${XDG_CONFIG_HOME:-$HOME/.config}/thunderbird"
        "$HOME/.var/app/org.mozilla.Thunderbird/.thunderbird"
        "$HOME/.var/app/org.mozilla.Thunderbird/config/thunderbird"
    )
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
        [[ -d "$prof" ]] && printf '%s\n' "$prof"
    done
}

mapfile -t tb_profiles < <(resolve_thunderbird_profiles)

if [[ -z "$tb_cmd" && ${#tb_profiles[@]} -eq 0 ]]; then
    skipped "Thunderbird"
fi

if [[ ${#tb_profiles[@]} -eq 0 ]]; then
    skipped "Thunderbird profile"
fi

# Helper to read keys from colors.toml (supports both Omarchy 4 semantic keys and Omarchy 3 ANSI keys)
colors_file="$theme_dir/colors.toml"
[[ -f "$colors_file" ]] || colors_file="$HOME/.local/state/omarchy/current/theme/colors.toml"
[[ -f "$colors_file" ]] || colors_file="$HOME/.config/omarchy/current/theme/colors.toml"

extract_color() {
    local key val
    [[ -f "$colors_file" ]] || return 1
    for key in "$@"; do
        val=$(awk -F'=' -v color="$key" '
            {
                k = $1
                gsub(/^[[:space:]"'\'']+|[[:space:]"'\'']+$/, "", k)
                if (k == color && match($0, /#([0-9a-fA-F]{6})/)) {
                    print substr($0, RSTART + 1, 6)
                    exit
                }
            }
        ' "$colors_file")
        if [[ -n "$val" ]]; then
            printf '%s\n' "$val"
            return 0
        fi
    done
    return 1
}

# Fallback core colors when executed standalone outside theme-set
if [[ -z "${primary_background:-}" || -z "${primary_foreground:-}" ]]; then
    if [[ ! -f "$colors_file" ]]; then
        error "colors.toml not found for Thunderbird theme"
    fi

    primary_foreground=$(extract_color "foreground" "fg" "color7" || true)
    primary_background=$(extract_color "background" "bg" "color0" || true)
    normal_red=$(extract_color "color1" "red" || true)
    normal_green=$(extract_color "color2" "green" || true)
    normal_yellow=$(extract_color "color3" "yellow" || true)
    normal_blue=$(extract_color "color4" "blue" "accent" || true)
    normal_magenta=$(extract_color "color5" "magenta" "purple" || true)
    normal_cyan=$(extract_color "color6" "cyan" || true)
    bright_red=$(extract_color "color9" "bright_red" "red" || true)
    bright_green=$(extract_color "color10" "bright_green" "green" || true)
    bright_yellow=$(extract_color "color11" "bright_yellow" "yellow" || true)
    bright_blue=$(extract_color "color12" "bright_blue" "blue" "accent" || true)
    bright_magenta=$(extract_color "color13" "bright_magenta" "magenta" "purple" || true)
    bright_cyan=$(extract_color "color14" "bright_cyan" "cyan" || true)
    bright_white=$(extract_color "color15" "bright_foreground" "foreground" || true)
fi

# Read Omarchy 4 semantic palette directly from colors.toml when available
theme_accent=$(extract_color "accent" || true)
theme_orange=$(extract_color "orange" "bright_yellow" "yellow" || true)
theme_darker_bg=$(extract_color "darker_background" || true)
theme_dark_bg=$(extract_color "dark_background" || true)
theme_lighter_bg=$(extract_color "lighter_background" || true)
theme_selection=$(extract_color "selection" "selection_background" || true)
theme_muted=$(extract_color "muted" || true)
theme_dark_fg=$(extract_color "dark_foreground" || true)
theme_light_fg=$(extract_color "light_foreground" || true)
theme_bright_fg=$(extract_color "bright_foreground" || true)

# Safe fallbacks if any palette entry is empty
normal_red="${normal_red:-$primary_foreground}"
normal_green="${normal_green:-$primary_foreground}"
normal_yellow="${normal_yellow:-$primary_foreground}"
normal_blue="${normal_blue:-$primary_foreground}"
normal_magenta="${normal_magenta:-$normal_blue}"
normal_cyan="${normal_cyan:-$normal_blue}"
bright_red="${bright_red:-$normal_red}"
bright_green="${bright_green:-$normal_green}"
bright_yellow="${bright_yellow:-$normal_yellow}"
bright_blue="${bright_blue:-$normal_blue}"
bright_magenta="${bright_magenta:-$normal_magenta}"
bright_cyan="${bright_cyan:-$normal_cyan}"
bright_white="${bright_white:-$primary_foreground}"
theme_accent="${theme_accent:-$normal_blue}"
theme_orange="${theme_orange:-$normal_yellow}"

clamp_channel() {
    local v=$1
    (( v < 0 )) && v=0
    (( v > 255 )) && v=255
    printf '%d' "$v"
}

shade_hex() {
    local hex=$1
    local delta=$2
    local r g b
    r=$(clamp_channel $(( 16#${hex:0:2} + delta )))
    g=$(clamp_channel $(( 16#${hex:2:2} + delta )))
    b=$(clamp_channel $(( 16#${hex:4:2} + delta )))
    printf '%02x%02x%02x' "$r" "$g" "$b"
}

luminance() {
    local hex=$1
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    echo $(( (r * 299 + g * 587 + b * 114) / 1000 ))
}

bg_lum=$(luminance "$primary_background")
fg_lum=$(luminance "$primary_foreground")
brand_lum=$(luminance "$theme_accent")
light_file="$theme_dir/light.mode"

c_bg="#${primary_background}"
if [[ "${theme_mode:-}" == "light" || -f "$light_file" || ( -z "${theme_mode:-}" && bg_lum -ge 128 ) ]]; then
    c_bg_darker="#${theme_darker_bg:-$(shade_hex "$primary_background" -14)}"
    c_bg_dark="#${theme_dark_bg:-$(shade_hex "$primary_background" -8)}"
    c_bg_alt="#${theme_dark_bg:-$(shade_hex "$primary_background" -6)}"
    c_bg_selection="#${theme_selection:-${selection_background:-$(shade_hex "$primary_background" -14)}}"
    c_bg_muted="#${theme_muted:-$(shade_hex "$primary_background" -24)}"
    c_fg="#${primary_foreground}"
    c_fg_bright="#${primary_foreground}"
    c_fg_muted="#${theme_dark_fg:-$(shade_hex "$primary_foreground" 70)}"
    c_fg_secondary="#${theme_light_fg:-$(shade_hex "$primary_foreground" 30)}"
else
    c_bg_darker="#${theme_darker_bg:-$(shade_hex "$primary_background" -10)}"
    c_bg_dark="#${theme_dark_bg:-$(shade_hex "$primary_background" -6)}"
    c_bg_alt="#${theme_lighter_bg:-$(shade_hex "$primary_background" 12)}"
    c_bg_selection="#${theme_selection:-${selection_background:-$(shade_hex "$primary_background" 20)}}"
    c_bg_muted="#${theme_muted:-${bright_black:-$(shade_hex "$primary_background" 32)}}"
    c_fg="#${primary_foreground}"
    c_fg_bright="#${theme_bright_fg:-$primary_foreground}"
    c_fg_muted="#${theme_dark_fg:-$(shade_hex "$primary_foreground" -60)}"
    c_fg_secondary="#${theme_light_fg:-$primary_foreground}"
fi

# Pick high-contrast foreground for elements placed on top of the brand accent
if (( bg_lum < fg_lum )); then
    darkest_color="#${primary_background}"
    lightest_color="#${primary_foreground}"
else
    darkest_color="#${primary_foreground}"
    lightest_color="#${primary_background}"
fi

if (( brand_lum >= 128 )); then
    c_on_accent="$darkest_color"
else
    c_on_accent="$lightest_color"
fi

c_border="color-mix(in srgb, ${c_bg_muted} 55%, ${c_bg})"
c_border_strong="${c_bg_muted}"
c_accent="#${theme_accent}"
c_accent_hover="color-mix(in srgb, ${c_accent} 82%, ${lightest_color})"
c_accent_pressed="color-mix(in srgb, ${c_accent} 82%, ${darkest_color})"

mkdir -p "$(dirname "$output_file")"

cat > "$output_file" << EOF
/* Omarchy palette for Thunderbird — auto-generated, do not edit */
:host,
:root {
  --omarchy-bg: ${c_bg};
  --omarchy-bg-darker: ${c_bg_darker};
  --omarchy-bg-dark: ${c_bg_dark};
  --omarchy-bg-alt: ${c_bg_alt};
  --omarchy-bg-selection: ${c_bg_selection};
  --omarchy-bg-muted: ${c_bg_muted};

  --omarchy-fg: ${c_fg};
  --omarchy-fg-bright: ${c_fg_bright};
  --omarchy-fg-secondary: ${c_fg_secondary};
  --omarchy-fg-muted: ${c_fg_muted};

  --omarchy-border: ${c_border};
  --omarchy-border-strong: ${c_border_strong};

  --omarchy-accent: ${c_accent};
  --omarchy-accent-hover: ${c_accent_hover};
  --omarchy-accent-pressed: ${c_accent_pressed};
  --omarchy-on-accent: ${c_on_accent};

  --omarchy-red: #${normal_red};
  --omarchy-bright-red: #${bright_red};
  --omarchy-orange: #${theme_orange};
  --omarchy-yellow: #${normal_yellow};
  --omarchy-bright-yellow: #${bright_yellow};
  --omarchy-green: #${normal_green};
  --omarchy-bright-green: #${bright_green};
  --omarchy-cyan: #${normal_cyan};
  --omarchy-bright-cyan: #${bright_cyan};
  --omarchy-blue: #${normal_blue};
  --omarchy-bright-blue: #${bright_blue};
  --omarchy-magenta: #${normal_magenta};
  --omarchy-bright-magenta: #${bright_magenta};
}
EOF

enable_userchrome() {
    local profile_dir="$1"
    local pref_name="toolkit.legacyUserProfileCustomizations.stylesheets"
    local pref_line="user_pref(\"${pref_name}\", true);"
    local user_js="$profile_dir/user.js"
    local prefs_js="$profile_dir/prefs.js"

    # Persist in user.js so Thunderbird does not overwrite it on shutdown
    if [[ ! -f "$user_js" ]] || ! grep -qF "$pref_name" "$user_js"; then
        printf '%s\n' "$pref_line" >> "$user_js"
    elif grep -q "user_pref(\"$pref_name\", false)" "$user_js"; then
        sed -i "s/user_pref(\"$pref_name\", false);/user_pref(\"$pref_name\", true);/" "$user_js"
    fi

    # Also update prefs.js when Thunderbird is not running
    if ! pgrep -x "thunderbird" >/dev/null 2>&1 && [[ -f "$prefs_js" ]]; then
        if grep -q "user_pref(\"$pref_name\"" "$prefs_js"; then
            if grep -q "user_pref(\"$pref_name\", false)" "$prefs_js"; then
                sed -i "s/user_pref(\"$pref_name\", false);/user_pref(\"$pref_name\", true);/" "$prefs_js"
            fi
        else
            printf '%s\n' "$pref_line" >> "$prefs_js"
        fi
    fi
}

apply_userchrome_css() {
    local target_file="$1"
    local tmp_user tmp_block
    tmp_user=$(mktemp)
    tmp_block=$(mktemp)

    cat > "$tmp_block" << 'CSSEOF'
@import url("./colors.css");

/* Omarchy Theme for Thunderbird (Supernova / Nebula / 128+) */
:host,
:root {
  /* Core layout surfaces & text */
  --layout-background-0: var(--omarchy-bg) !important;
  --layout-background-1: var(--omarchy-bg-dark) !important;
  --layout-background-2: var(--omarchy-bg-alt) !important;
  --layout-background-3: var(--omarchy-bg-selection) !important;
  --layout-background-4: var(--omarchy-bg-muted) !important;

  --layout-color-0: var(--omarchy-fg-bright) !important;
  --layout-color-1: var(--omarchy-fg) !important;
  --layout-color-2: var(--omarchy-fg-secondary) !important;
  --layout-color-3: var(--omarchy-fg-muted) !important;

  --layout-border-0: var(--omarchy-border) !important;
  --layout-border-1: var(--omarchy-border-strong) !important;
  --layout-border-2: var(--omarchy-border-strong) !important;

  /* Bolt design-system surfaces & borders */
  --color-surface-base: var(--omarchy-bg) !important;
  --color-surface-lower: var(--omarchy-bg-darker) !important;
  --color-surface-subtle: var(--omarchy-bg-alt) !important;
  --color-surface-raised: var(--omarchy-bg-alt) !important;
  --color-surface-deep: var(--omarchy-bg-selection) !important;
  --color-surface-border: var(--omarchy-border) !important;
  --color-surface-border-intense: var(--omarchy-border-strong) !important;
  --color-neutral-200: var(--omarchy-border) !important;

  /* Bolt text & semantic tokens */
  --color-text-base: var(--omarchy-fg) !important;
  --color-text-secondary: var(--omarchy-fg-secondary) !important;
  --color-text-muted: var(--omarchy-fg-muted) !important;
  --color-text-brand: var(--omarchy-accent) !important;
  --color-text-highlight: var(--omarchy-bright-cyan) !important;
  --color-text-success: var(--omarchy-green) !important;
  --color-text-warning: var(--omarchy-yellow) !important;
  --color-text-critical: var(--omarchy-red) !important;

  --color-primary-soft: color-mix(in srgb, var(--omarchy-accent) 18%, var(--omarchy-bg)) !important;
  --color-primary-default: var(--omarchy-accent) !important;
  --color-primary-hover: var(--omarchy-accent-hover) !important;
  --color-primary-pressed: var(--omarchy-accent-pressed) !important;
  --primary: var(--omarchy-accent) !important;

  --color-secondary-default: var(--omarchy-bright-magenta) !important;
  --color-secondary-hover: var(--omarchy-magenta) !important;
  --color-success-default: var(--omarchy-green) !important;
  --color-success-hover: var(--omarchy-bright-green) !important;
  --color-warning-default: var(--omarchy-yellow) !important;
  --color-warning-hover: var(--omarchy-bright-yellow) !important;
  --color-critical-default: var(--omarchy-red) !important;
  --color-critical-hover: var(--omarchy-bright-red) !important;

  /* Window, tabs, toolbars & sidebars */
  --lwt-accent-color: var(--omarchy-bg-dark) !important;
  --lwt-text-color: var(--omarchy-fg) !important;
  --toolbar-bgcolor: var(--omarchy-bg-dark) !important;
  --toolbar-background-color: var(--omarchy-bg-dark) !important;
  --toolbar-text-color: var(--omarchy-fg) !important;
  --toolbar-color: var(--omarchy-fg) !important;
  --toolbarseparator-color: var(--omarchy-border) !important;
  --chrome-content-separator-color: var(--omarchy-border) !important;
  --lwt-tabs-border-color: var(--omarchy-border) !important;
  --tabline-color: var(--omarchy-accent) !important;

  --sidebar-background-color: var(--omarchy-bg-dark) !important;
  --sidebar-background: var(--omarchy-bg-dark) !important;
  --sidebar-text-color: var(--omarchy-fg) !important;
  --sidebar-color: var(--omarchy-fg) !important;
  --sidebar-border-color: var(--omarchy-border) !important;
  --sidebar-border: var(--omarchy-border) !important;

  /* Search bar & inputs */
  --toolbar-field-background-color: var(--omarchy-bg) !important;
  --toolbar-field-color: var(--omarchy-fg-bright) !important;
  --toolbar-field-border-color: var(--omarchy-border-strong) !important;
  --toolbar-field-focus-background-color: var(--omarchy-bg) !important;
  --toolbar-field-focus-border-color: var(--omarchy-bright-cyan) !important;
  --search-bar-background: var(--omarchy-bg) !important;
  --search-bar-focus-background: var(--omarchy-bg) !important;
  --search-bar-border-color: var(--omarchy-border-strong) !important;
  --search-bar-color: var(--omarchy-fg-bright) !important;

  /* Selection, buttons & links */
  --selected-item-color: var(--omarchy-accent) !important;
  --selected-item-text-color: var(--omarchy-on-accent) !important;
  --button-background-color: var(--omarchy-bg-alt) !important;
  --button-hover-background-color: var(--omarchy-bg-selection) !important;
  --button-active-background-color: var(--omarchy-bg-muted) !important;
  --button-border-color: var(--omarchy-border-strong) !important;
  --button-text-color: var(--omarchy-fg-bright) !important;

  --button-primary-background-color: var(--omarchy-accent) !important;
  --button-primary-hover-background-color: var(--omarchy-accent-hover) !important;
  --button-primary-active-background-color: var(--omarchy-accent-pressed) !important;
  --button-primary-text-color: var(--omarchy-on-accent) !important;
  --button-primary-border-color: var(--omarchy-accent) !important;

  --button-destructive-background-color: var(--omarchy-red) !important;
  --button-destructive-hover-background-color: var(--omarchy-bright-red) !important;
  --button-destructive-text-color: var(--omarchy-on-accent) !important;

  --link-color: var(--omarchy-bright-cyan) !important;
  --link-color-hover: var(--omarchy-cyan) !important;
  --button-link-text-color: var(--omarchy-bright-cyan) !important;

  /* Spaces toolbar (left vertical icon rail) */
  --spaces-bg-color: var(--omarchy-bg-darker) !important;
  --spaces-bg-image: none !important;
  --spaces-button-text-color: var(--omarchy-fg-secondary) !important;
  --spaces-button-active-bg-color: var(--omarchy-accent) !important;
  --spaces-button-active-text-color: var(--omarchy-on-accent) !important;
  --spaces-button-badge-bg-color: var(--omarchy-red) !important;
  --spaces-button-badge-text-color: var(--omarchy-on-accent) !important;

  /* Folder icons (full Omarchy semantic palette) */
  --folder-color-inbox: var(--omarchy-accent) !important;
  --folder-color-draft: var(--omarchy-bright-magenta) !important;
  --folder-color-sent: var(--omarchy-green) !important;
  --folder-color-archive: var(--omarchy-yellow) !important;
  --folder-color-spam: var(--omarchy-red) !important;
  --folder-color-warning: var(--omarchy-red) !important;
  --folder-color-trash: var(--omarchy-fg-muted) !important;
  --folder-color-outbox: var(--omarchy-bright-cyan) !important;
  --folder-color-rss: var(--omarchy-orange) !important;
  --folder-color-folder-rss: var(--omarchy-orange) !important;
  --folder-color-folder: var(--omarchy-yellow) !important;
  --folder-color-folder-filter: var(--omarchy-magenta) !important;
  --new-folder-color: var(--omarchy-bright-cyan) !important;

  /* Folder pane & thread pane list/card colors */
  --tree-view-bg: var(--omarchy-bg) !important;
  --tree-view-color: var(--omarchy-fg) !important;
  --treeitem-background-hover: var(--omarchy-bg-selection) !important;
  --treeitem-background-selected: color-mix(in srgb, var(--omarchy-accent) 18%, var(--omarchy-bg-alt)) !important;
  --treeitem-background-active: var(--omarchy-accent) !important;
  --treeitem-text-active: var(--omarchy-on-accent) !important;

  --folderpane-unread-count-background: var(--omarchy-bg-selection) !important;
  --folderpane-unread-count-text: var(--omarchy-fg-bright) !important;
  --folderpane-total-count-background: var(--omarchy-bg-alt) !important;
  --folderpane-total-count-text: var(--omarchy-fg-secondary) !important;
  --folderpane-unread-new-count-background: var(--omarchy-accent) !important;

  --thread-pane-flag-fill: var(--omarchy-orange) !important;
  --thread-pane-flag-stroke: var(--omarchy-bright-yellow) !important;
  --thread-pane-unread-fill: var(--omarchy-green) !important;
  --thread-pane-unread-stroke: var(--omarchy-green) !important;
  --thread-pane-spam-fill: var(--omarchy-red) !important;
  --thread-pane-spam-stroke: var(--omarchy-bright-red) !important;
  --new-subject-color: var(--omarchy-bright-cyan) !important;
  --new-color: var(--omarchy-bright-cyan) !important;

  /* List container selection highlights */
  --list-container-background-hover: var(--omarchy-bg-selection) !important;
  --list-container-border-hover: var(--omarchy-border-strong) !important;
  --list-container-background-selected: color-mix(in srgb, var(--omarchy-accent) 14%, var(--omarchy-bg-alt)) !important;
  --list-container-border-selected: color-mix(in srgb, var(--omarchy-accent) 40%, var(--omarchy-border)) !important;
  --list-container-background-selected-current: color-mix(in srgb, var(--omarchy-accent) 22%, var(--omarchy-bg-alt)) !important;
  --list-container-border-selected-current: var(--omarchy-accent) !important;
  --list-container-background-selected-focused: color-mix(in srgb, var(--omarchy-accent) 16%, var(--omarchy-bg-alt)) !important;
  --list-container-background-selected-current-focused: color-mix(in srgb, var(--omarchy-accent) 24%, var(--omarchy-bg-alt)) !important;
  --list-container-border-selected-current-focused: var(--omarchy-accent) !important;

  /* Popups & context menus */
  --panel-background-color: var(--omarchy-bg-alt) !important;
  --panel-text-color: var(--omarchy-fg-bright) !important;
  --panel-border-color: var(--omarchy-border-strong) !important;
  --panel-separator-color: var(--omarchy-border) !important;
  --arrowpanel-background: var(--omarchy-bg-alt) !important;
  --arrowpanel-color: var(--omarchy-fg-bright) !important;
  --arrowpanel-border-color: var(--omarchy-border-strong) !important;
}

/* Main window chrome & bars */
#messengerWindow,
#navigation-toolbox,
#tabs-toolbar,
#toolbar-menubar,
#unifiedToolbar,
unified-toolbar {
  background-color: var(--omarchy-bg-dark) !important;
  color: var(--omarchy-fg) !important;
}

.tabmail-tab[selected="true"] .tab-background {
  background-color: var(--omarchy-bg) !important;
  border-top: 2px solid var(--omarchy-accent) !important;
}

#spacesToolbar {
  background-color: var(--omarchy-bg-darker) !important;
  border-inline-end: 1px solid var(--omarchy-border) !important;
}

#folderPane,
#folderPaneHeaderBar {
  background-color: var(--omarchy-bg-dark) !important;
  color: var(--omarchy-fg) !important;
}

#threadPane,
#threadPaneHeaderBar,
#quick-filter-bar {
  background-color: var(--omarchy-bg) !important;
  color: var(--omarchy-fg) !important;
}

/* Message header & card metadata accents */
#messageHeader,
.message-header-container,
#msgHeaderView {
  background-color: var(--omarchy-bg-dark) !important;
  color: var(--omarchy-fg) !important;
  border-bottom: 1px solid var(--omarchy-border) !important;
}

#expandedsubjectBox,
.header-recipient,
.thread-card-container .sender {
  color: var(--omarchy-fg-bright) !important;
}

.thread-card-container .date,
#dateLabel {
  color: var(--omarchy-orange) !important;
}

tr[data-properties~="unread"] .subject,
tr[data-properties~="unread"] .thread-card-subject-container .subject {
  color: var(--omarchy-bright-cyan) !important;
}

/* Status bar */
#status-bar {
  background-color: var(--omarchy-bg-darker) !important;
  color: var(--omarchy-fg-muted) !important;
  border-top: 1px solid var(--omarchy-border) !important;
}

/* Menus & popups */
menupopup,
panel {
  --panel-background: var(--omarchy-bg-alt) !important;
  --panel-color: var(--omarchy-fg-bright) !important;
  --panel-border-color: var(--omarchy-border-strong) !important;
}
CSSEOF

    if [[ -f "$target_file" ]]; then
        awk -v start="$marker_start" -v end="$marker_end" '
            $0 == start { skip=1; next }
            $0 == end { skip=0; next }
            !skip {
                if (!seen && /^[[:space:]]*$/) next
                seen=1
                print
            }
        ' "$target_file" > "$tmp_user"
    fi

    {
        printf '%s\n' "$marker_start"
        cat "$tmp_block"
        printf '%s\n' "$marker_end"
        if [[ -s "$tmp_user" ]]; then
            printf '\n'
            cat "$tmp_user"
        fi
    } > "${tmp_user}.merged"

    mv "${tmp_user}.merged" "$target_file"
    rm -f "$tmp_user" "$tmp_block"
}

for profile_dir in "${tb_profiles[@]}"; do
    enable_userchrome "$profile_dir"
    mkdir -p "$profile_dir/chrome"
    cp -f "$output_file" "$profile_dir/chrome/colors.css"
    apply_userchrome_css "$profile_dir/chrome/userChrome.css"
done

require_restart "thunderbird"
success "Thunderbird theme updated!"
exit 0
