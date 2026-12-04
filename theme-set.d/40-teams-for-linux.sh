#!/bin/bash

theme_dir="${omarchy_theme_dir:-$HOME/.config/omarchy/current/theme}"
output_file="$theme_dir/teams-for-linux.css"

# Detect Teams for Linux installations (native/AUR and Flatpak)
teams_dirs=()
xdg_teams_dir="${XDG_CONFIG_HOME:-$HOME/.config}/teams-for-linux"
flatpak_teams_dir="$HOME/.var/app/com.github.IsmaelMartinez.teams_for_linux/config/teams-for-linux"

if [[ -d "$xdg_teams_dir" ]] || command -v teams-for-linux >/dev/null 2>&1; then
    teams_dirs+=("$xdg_teams_dir")
fi

if [[ -d "$flatpak_teams_dir" ]] || [[ -d "$HOME/.var/app/com.github.IsmaelMartinez.teams_for_linux" ]] || { command -v flatpak >/dev/null 2>&1 && flatpak info com.github.IsmaelMartinez.teams_for_linux >/dev/null 2>&1; }; then
    teams_dirs+=("$flatpak_teams_dir")
fi

if [[ ${#teams_dirs[@]} -eq 0 ]]; then
    skipped "Teams for Linux"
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
        error "colors.toml not found for Teams for Linux theme"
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
theme_dark_bg=$(extract_color "dark_background" || true)
theme_lighter_bg=$(extract_color "lighter_background" || true)
theme_selection=$(extract_color "selection" "selection_background" || true)
theme_muted=$(extract_color "muted" || true)
theme_dark_fg=$(extract_color "dark_foreground" || true)
theme_bright_fg=$(extract_color "bright_foreground" || true)

# Guarantee safe fallbacks if any palette entry is empty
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

c_bg1="#${primary_background}"

if [[ "${theme_mode:-}" == "light" || -f "$light_file" || ( -z "${theme_mode:-}" && bg_lum -ge 128 ) ]]; then
    c_bg_rail="#${theme_dark_bg:-$(shade_hex "$primary_background" -8)}"
    c_bg2="#${theme_dark_bg:-$(shade_hex "$primary_background" -6)}"
    c_bg3="#${theme_selection:-${selection_background:-$(shade_hex "$primary_background" -14)}}"
    c_stroke1="#${theme_muted:-$(shade_hex "$primary_background" -24)}"
    c_fg1="#${primary_foreground}"
    c_fg4="#${theme_dark_fg:-$(shade_hex "$primary_foreground" 70)}"
else
    c_bg_rail="#${theme_dark_bg:-$primary_background}"
    c_bg2="#${theme_lighter_bg:-$(shade_hex "$primary_background" 10)}"
    c_bg3="#${theme_selection:-${selection_background:-$(shade_hex "$primary_background" 20)}}"
    c_stroke1="#${theme_muted:-${bright_black:-$(shade_hex "$primary_background" 30)}}"
    c_fg1="#${theme_bright_fg:-$primary_foreground}"
    c_fg4="#${theme_dark_fg:-$(shade_hex "$primary_foreground" -60)}"
fi

c_bg4="color-mix(in srgb, ${c_bg3} 65%, ${c_stroke1})"
c_bg5="color-mix(in srgb, ${c_bg3} 40%, ${c_stroke1})"
c_bg6="${c_stroke1}"
c_fg2="color-mix(in srgb, ${c_fg1} 80%, ${c_fg4})"
c_fg3="color-mix(in srgb, ${c_fg1} 55%, ${c_fg4})"
c_stroke2="color-mix(in srgb, ${c_stroke1} 70%, ${c_bg1})"
c_stroke3="color-mix(in srgb, ${c_stroke1} 45%, ${c_bg1})"
c_stroke_disabled="color-mix(in srgb, ${c_stroke1} 30%, ${c_bg1})"

# Pick high-contrast foreground for elements placed on top of the brand accent
if (( bg_lum < fg_lum )); then
    darkest_color="#${primary_background}"
    lightest_color="#${primary_foreground}"
else
    darkest_color="#${primary_foreground}"
    lightest_color="#${primary_background}"
fi

if (( brand_lum >= 128 )); then
    b_on_brand="$darkest_color"
else
    b_on_brand="$lightest_color"
fi

# Brand/accent derived shades from the theme's accent color
b_brand="#${theme_accent}"
b_brand_hover="color-mix(in srgb, ${b_brand} 82%, ${lightest_color})"
b_brand_pressed="color-mix(in srgb, ${b_brand} 82%, ${darkest_color})"
b_brand_bg2="color-mix(in srgb, ${b_brand} 24%, ${c_bg1})"
b_brand_bg3="color-mix(in srgb, ${b_brand} 16%, ${c_bg1})"
b_brand_bg4="color-mix(in srgb, ${b_brand} 10%, ${c_bg1})"
b_compound_stroke="${b_brand_hover}"
b_compound_stroke_hover="#${bright_white}"

mkdir -p "$(dirname "$output_file")"

cat > "$output_file" << CSSEOF
/* Omarchy theme for Teams for Linux — auto-generated, do not edit */

/* ── Fluent UI v9 design tokens ── */
.fui-FluentProvider {
  --colorNeutralBackground1: ${c_bg1} !important;
  --colorNeutralBackground2: ${c_bg2} !important;
  --colorNeutralBackground3: ${c_bg3} !important;
  --colorNeutralBackground4: ${c_bg4} !important;
  --colorNeutralBackground5: ${c_bg5} !important;
  --colorNeutralBackground6: ${c_bg6} !important;
  --colorNeutralBackground1Hover: ${c_bg2} !important;
  --colorNeutralBackground2Hover: ${c_bg3} !important;
  --colorNeutralBackground3Hover: ${c_bg3} !important;
  --colorNeutralBackground4Hover: ${c_bg4} !important;
  --colorNeutralBackground1Pressed: ${c_bg4} !important;
  --colorNeutralBackground2Pressed: ${c_bg4} !important;
  --colorNeutralBackground3Pressed: ${c_bg4} !important;
  --colorNeutralBackground4Pressed: ${c_bg5} !important;
  --colorNeutralBackground1Selected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  --colorNeutralBackground2Selected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  --colorNeutralBackground3Selected: color-mix(in srgb, ${b_brand} 22%, ${c_bg2}) !important;
  --colorNeutralBackground4Selected: color-mix(in srgb, ${b_brand} 24%, ${c_bg2}) !important;
  --colorNeutralBackground5Selected: color-mix(in srgb, ${b_brand} 24%, ${c_bg2}) !important;
  --colorNeutralBackground6Selected: color-mix(in srgb, ${b_brand} 24%, ${c_bg2}) !important;
  --colorNeutralBackgroundDisabled: ${c_stroke_disabled} !important;
  --colorNeutralBackgroundStatic: ${c_bg2} !important;
  --colorNeutralBackgroundAlpha: color-mix(in srgb, ${c_bg2} 92%, transparent) !important;
  --colorNeutralBackgroundAlpha2: color-mix(in srgb, ${c_bg1} 88%, transparent) !important;
  --colorNeutralBackgroundInverted: ${c_bg2} !important;
  --colorNeutralBackgroundInvertedHover: ${c_bg3} !important;
  --colorNeutralBackgroundInvertedSelected: ${c_bg3} !important;

  --colorSubtleBackground: transparent !important;
  --colorSubtleBackgroundHover: ${c_bg3} !important;
  --colorSubtleBackgroundPressed: ${c_bg4} !important;
  --colorSubtleBackgroundSelected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  --colorSubtleBackgroundLightAlphaHover: ${c_bg3} !important;
  --colorSubtleBackgroundLightAlphaPressed: ${c_bg4} !important;
  --colorSubtleBackgroundLightAlphaSelected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  --colorSubtleBackgroundInverted: transparent !important;
  --colorSubtleBackgroundInvertedHover: ${c_bg3} !important;
  --colorSubtleBackgroundInvertedPressed: ${c_bg4} !important;
  --colorSubtleBackgroundInvertedSelected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;

  --colorTransparentBackground: transparent !important;
  --colorTransparentBackgroundHover: ${c_bg3} !important;
  --colorTransparentBackgroundPressed: ${c_bg4} !important;
  --colorTransparentBackgroundSelected: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;

  --colorNeutralForeground1: ${c_fg1} !important;
  --colorNeutralForeground2: ${c_fg2} !important;
  --colorNeutralForeground3: ${c_fg3} !important;
  --colorNeutralForeground4: ${c_fg4} !important;
  --colorNeutralForeground1Hover: ${c_fg1} !important;
  --colorNeutralForeground2Hover: ${c_fg1} !important;
  --colorNeutralForeground3Hover: ${c_fg2} !important;
  --colorNeutralForeground1Selected: ${c_fg1} !important;
  --colorNeutralForeground1Static: ${c_fg1} !important;
  --colorNeutralForegroundDisabled: ${c_fg4} !important;
  --colorNeutralForegroundInverted: ${c_bg1} !important;
  --colorNeutralForegroundInvertedHover: ${c_fg1} !important;
  --colorNeutralForegroundInvertedSelected: ${c_fg1} !important;
  --colorNeutralForegroundOnBrand: ${b_on_brand} !important;
  --colorNeutralForegroundStaticInverted: ${c_bg1} !important;

  --colorNeutralStroke1: ${c_stroke1} !important;
  --colorNeutralStroke1Hover: ${b_brand} !important;
  --colorNeutralStroke1Pressed: ${b_brand_pressed} !important;
  --colorNeutralStroke1Selected: ${b_brand} !important;
  --colorNeutralStroke2: ${c_stroke2} !important;
  --colorNeutralStroke3: ${c_stroke3} !important;
  --colorNeutralStrokeSubtle: ${c_stroke3} !important;
  --colorNeutralStrokeDisabled: ${c_stroke_disabled} !important;
  --colorNeutralStrokeAccessible: ${c_stroke2} !important;
  --colorNeutralStrokeAccessibleHover: ${b_brand} !important;
  --colorNeutralStrokeAccessiblePressed: ${b_brand_pressed} !important;
  --colorNeutralStrokeAccessibleSelected: ${b_brand} !important;

  --colorBrandBackground: ${b_brand} !important;
  --colorBrandBackgroundHover: ${b_brand_hover} !important;
  --colorBrandBackgroundPressed: ${b_brand_pressed} !important;
  --colorBrandBackgroundSelected: ${b_brand_hover} !important;
  --colorBrandBackgroundDisabled: ${c_stroke_disabled} !important;
  --colorBrandBackground2: ${b_brand_bg2} !important;
  --colorBrandBackground2Hover: ${b_brand_bg2} !important;
  --colorBrandBackground2Pressed: ${b_brand_bg2} !important;
  --colorBrandBackground3Static: ${b_brand_bg3} !important;
  --colorBrandBackground4Static: ${b_brand_bg4} !important;
  --colorBrandBackgroundStatic: ${b_brand} !important;
  --colorBrandBackgroundInverted: ${c_bg1} !important;
  --colorBrandBackgroundInvertedHover: ${c_bg2} !important;
  --colorBrandBackgroundInvertedPressed: ${c_bg3} !important;
  --colorBrandBackgroundInvertedSelected: ${c_bg2} !important;

  --colorBrandForeground1: ${b_brand} !important;
  --colorBrandForeground2: ${b_brand_hover} !important;
  --colorBrandForeground2Hover: ${b_brand_hover} !important;
  --colorBrandForeground2Pressed: ${b_brand_pressed} !important;
  --colorBrandForegroundDisabled: ${c_fg4} !important;
  --colorBrandForegroundInverted: ${b_brand} !important;
  --colorBrandForegroundInvertedHover: ${b_brand_hover} !important;
  --colorBrandForegroundInvertedPressed: ${b_brand_pressed} !important;
  --colorBrandForegroundOnLight: ${b_brand} !important;
  --colorBrandForegroundOnLightHover: ${b_brand_hover} !important;
  --colorBrandForegroundOnLightPressed: ${b_brand_pressed} !important;
  --colorBrandForegroundOnLightSelected: ${b_brand_hover} !important;
  --colorBrandForegroundLink: ${b_brand} !important;
  --colorBrandForegroundLinkHover: ${b_brand_hover} !important;
  --colorBrandForegroundLinkPressed: ${b_brand_pressed} !important;
  --colorBrandForegroundLinkSelected: ${b_brand_hover} !important;

  --colorBrandStroke1: ${b_brand} !important;
  --colorBrandStroke2: ${b_brand_hover} !important;
  --colorBrandStroke2Hover: ${b_brand_hover} !important;
  --colorBrandStroke2Pressed: ${b_brand_pressed} !important;
  --colorBrandStroke2Contrast: ${b_brand_hover} !important;
  --colorBrandStrokeDisabled: ${c_stroke_disabled} !important;

  --colorCompoundBrandBackground: ${b_brand} !important;
  --colorCompoundBrandBackgroundHover: ${b_brand_hover} !important;
  --colorCompoundBrandBackgroundPressed: ${b_brand_pressed} !important;
  --colorCompoundBrandForeground1: ${b_brand} !important;
  --colorCompoundBrandForeground1Hover: ${b_brand_hover} !important;
  --colorCompoundBrandForeground1Pressed: ${b_brand_pressed} !important;
  --colorCompoundBrandStroke1: ${b_brand} !important;
  --colorCompoundBrandStroke2: ${b_brand_hover} !important;
  --colorCompoundBrandStroke: ${b_compound_stroke} !important;
  --colorCompoundBrandStrokeHover: ${b_compound_stroke_hover} !important;
  --colorCompoundBrandStrokePressed: ${b_brand_pressed} !important;

  /* Teams-specific brand + neutral-brand tokens that otherwise stay purple */
  --colorTeamsBrand1Hover: ${b_brand_hover} !important;
  --colorTeamsBrand1Pressed: ${b_brand_pressed} !important;
  --colorTeamsBrand1Selected: ${b_brand_hover} !important;
  --colorNeutralForeground2BrandHover: ${b_brand_hover} !important;
  --colorNeutralForeground2BrandPressed: ${b_brand_pressed} !important;
  --colorNeutralForeground2BrandSelected: ${b_brand_hover} !important;
  --colorNeutralForeground3BrandHover: ${b_brand_hover} !important;
  --colorNeutralForeground3BrandPressed: ${b_brand_pressed} !important;
  --colorNeutralForeground3BrandSelected: ${b_brand_hover} !important;
  --colorNeutralStrokeOnBrand: ${b_on_brand} !important;
  --colorNeutralStrokeOnBrand2: ${b_on_brand} !important;
  --colorNeutralStrokeOnBrand2Hover: ${b_on_brand} !important;
  --colorNeutralStrokeOnBrand2Pressed: ${b_on_brand} !important;
  --colorNeutralStrokeOnBrand2Selected: ${b_on_brand} !important;

  --colorPaletteRedBackground1: #${normal_red} !important;
  --colorPaletteRedBackground2: #${bright_red} !important;
  --colorPaletteRedForeground1: #${normal_red} !important;
  --colorPaletteRedForeground3: #${bright_red} !important;
  --colorPaletteRedBorder1: #${normal_red} !important;
  --colorPaletteRedBorder2: #${bright_red} !important;

  --colorPaletteGreenBackground1: #${normal_green} !important;
  --colorPaletteGreenBackground2: #${bright_green} !important;
  --colorPaletteGreenForeground1: #${normal_green} !important;
  --colorPaletteGreenForeground3: #${bright_green} !important;
  --colorPaletteGreenBorder1: #${normal_green} !important;
  --colorPaletteGreenBorder2: #${bright_green} !important;

  --colorPaletteYellowBackground1: #${normal_yellow} !important;
  --colorPaletteYellowBackground2: #${bright_yellow} !important;
  --colorPaletteYellowForeground1: #${normal_yellow} !important;
  --colorPaletteYellowForeground3: #${bright_yellow} !important;
  --colorPaletteYellowBorder1: #${normal_yellow} !important;
  --colorPaletteYellowBorder2: #${bright_yellow} !important;

  --colorPaletteBlueBackground1: #${normal_blue} !important;
  --colorPaletteBlueBackground2: #${bright_blue} !important;
  --colorPaletteBlueForeground1: #${normal_blue} !important;
  --colorPaletteBlueForeground3: #${bright_blue} !important;
  --colorPaletteBlueBorder1: #${normal_blue} !important;
  --colorPaletteBlueBorder2: #${bright_blue} !important;

  --colorPaletteTealBackground1: #${normal_cyan} !important;
  --colorPaletteTealBackground2: #${bright_cyan} !important;
  --colorPaletteTealForeground1: #${normal_cyan} !important;
  --colorPaletteTealForeground3: #${bright_cyan} !important;

  --colorPalettePurpleBackground1: #${normal_magenta} !important;
  --colorPalettePurpleBackground2: #${bright_magenta} !important;
  --colorPalettePurpleForeground1: #${normal_magenta} !important;
  --colorPalettePurpleForeground3: #${bright_magenta} !important;

  --colorPaletteMaroonBackground1: #${normal_red} !important;
  --colorPaletteMaroonBackground2: #${bright_red} !important;

  --colorStatusSuccessBackground1: #${normal_green} !important;
  --colorStatusSuccessForeground1: #${normal_green} !important;
  --colorStatusSuccessForeground2: #${bright_green} !important;
  --colorStatusWarningBackground1: #${normal_yellow} !important;
  --colorStatusWarningForeground1: #${normal_yellow} !important;
  --colorStatusWarningForeground2: #${bright_yellow} !important;
  --colorStatusDangerBackground1: #${normal_red} !important;
  --colorStatusDangerForeground1: #${normal_red} !important;
  --colorStatusDangerForeground2: #${bright_red} !important;

  --shadow4: 0 1px 3px rgba(0, 0, 0, 0.12) !important;
  --shadow8: 0 2px 6px rgba(0, 0, 0, 0.14) !important;
}

/* ── Title bar ── */
.fui-FluentProvider [data-tid="app-layout-area--title-bar"],
.fui-FluentProvider [data-tid="title-bar"],
.fui-FluentProvider [data-testid="titlebar"] {
  background-color: ${c_bg_rail} !important;
}

/* ── App bar (left icon rail / drawer) — uniform background top to bottom ── */
.fui-FluentProvider [data-tid="app-layout-area--nav"],
.fui-FluentProvider [data-tid="app-layout-area--nav"] > *,
.fui-FluentProvider [data-tid="app-layout-area--nav"] [data-tid="app-bar-wrapper"] ~ *,
.fui-FluentProvider [data-tid="app-bar-wrapper"],
.fui-FluentProvider [data-tid="app-bar-wrapper"] > *,
.fui-FluentProvider [data-tid="app-bar"],
.fui-FluentProvider [data-tid="app-bar"] > *,
.fui-FluentProvider .fui-NavDrawer,
.fui-FluentProvider .fui-NavDrawerBody,
.fui-FluentProvider .fui-DrawerSurface,
.fui-FluentProvider .fui-DrawerBody,
.fui-FluentProvider nav[aria-label] {
  background-color: ${c_bg_rail} !important;
}

/* ── Sidebar / chat list (darker surface matching IDE/shell chrome) ── */
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"],
.fui-FluentProvider [data-testid="simple-collab-rail"],
.fui-FluentProvider [data-tid="sidebar"] {
  background-color: ${c_bg_rail} !important;
  border-right: 1px solid ${c_stroke2} !important;
}

/* Active / selected and hovered chat rows in the sidebar */
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [aria-selected="true"],
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [aria-selected="true"] > div,
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [aria-current="page"],
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [aria-current="true"],
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [data-is-selected="true"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"][aria-selected="true"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"][aria-selected="true"] > div,
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"][aria-selected="true"],
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"][aria-selected="true"] > div,
.fui-FluentProvider [data-tid="chat-list-item"][aria-selected="true"],
.fui-FluentProvider [data-tid="list-item"][aria-selected="true"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [aria-current="page"],
.fui-FluentProvider [data-tid="sidebar"] [aria-current="page"] {
  background-color: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [role="treeitem"][aria-selected="true"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"][aria-selected="true"],
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"][aria-selected="true"],
.fui-FluentProvider [data-tid="chat-list-item"][aria-selected="true"],
.fui-FluentProvider [data-tid="list-item"][aria-selected="true"] {
  border-left: 3px solid ${b_brand} !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"]:hover,
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"]:hover,
.fui-FluentProvider [data-tid="chat-list-item"]:hover {
  background-color: ${c_bg3} !important;
}

/* Sidebar section headings (Favorites, Chats), timestamps & filter pills */
.fui-FluentProvider [data-testid="simple-collab-rail"] h2,
.fui-FluentProvider [data-tid="sidebar"] h2,
.fui-FluentProvider [data-tid="chat-list-section-header"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="button"][aria-expanded],
.fui-FluentProvider [data-tid="sidebar"] [role="button"][aria-expanded] {
  color: #${bright_cyan} !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] time,
.fui-FluentProvider [data-tid="sidebar"] time,
.fui-FluentProvider [data-testid="simple-collab-rail"] [data-tid*="timestamp"],
.fui-FluentProvider [data-tid="sidebar"] [data-tid*="timestamp"] {
  color: #${theme_orange} !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] [data-tid="chat-pane-header"] button svg,
.fui-FluentProvider [data-tid="sidebar"] [data-tid="chat-pane-header"] button svg {
  color: #${normal_cyan} !important;
  fill: #${normal_cyan} !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] button[aria-pressed="true"],
.fui-FluentProvider [data-tid="sidebar"] button[aria-pressed="true"] {
  background-color: #${normal_magenta} !important;
  border-color: #${normal_magenta} !important;
  color: ${b_on_brand} !important;
}

/* ── Search box, inputs, popovers, menus & floating reaction toolbar ── */
.fui-FluentProvider [data-tid="title-bar"] [role="search"],
.fui-FluentProvider [data-testid="titlebar"] [role="search"],
.fui-FluentProvider [data-tid="AUTOSUGGEST_INPUT"],
.fui-FluentProvider .fui-SearchBox,
.fui-FluentProvider .fui-Input {
  background-color: ${c_bg2} !important;
  border-color: ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="title-bar"] [role="search"]:focus-within,
.fui-FluentProvider [data-testid="titlebar"] [role="search"]:focus-within,
.fui-FluentProvider .fui-SearchBox:focus-within,
.fui-FluentProvider .fui-Input:focus-within {
  border-color: ${b_brand} !important;
}
.fui-FluentProvider [data-tid="AUTOSUGGEST_INPUT"] input,
.fui-FluentProvider .fui-SearchBox input,
.fui-FluentProvider .fui-Input input {
  background-color: transparent !important;
  color: ${c_fg1} !important;
}

.fui-FluentProvider .fui-PopoverSurface,
.fui-FluentProvider .fui-MenuPopover,
.fui-FluentProvider .fui-DialogSurface,
.fui-FluentProvider [data-tid="message-actions-toolbar"],
.fui-FluentProvider [data-tid="reaction-picker-bar"],
.fui-FluentProvider [role="menu"] {
  background-color: ${c_bg2} !important;
  border-color: ${c_stroke1} !important;
  color: ${c_fg1} !important;
}

/* Unread & notification count badges */
.fui-FluentProvider .fui-CounterBadge,
.fui-FluentProvider [data-tid="unread-count-badge"] {
  background-color: #${normal_red} !important;
  color: ${b_on_brand} !important;
}

/* ── Entity header / channel header ── */
.fui-FluentProvider [data-tid="entity-header"] {
  background-color: ${c_bg1} !important;
  border-bottom: 1px solid ${c_stroke2} !important;
}
.fui-FluentProvider [data-tid="entity-header"] [data-tid*="call"] svg,
.fui-FluentProvider [data-tid="entity-header"] [data-tid*="video"] svg,
.fui-FluentProvider [data-tid="entity-header"] [data-tid*="meet"] svg,
.fui-FluentProvider [data-tid="entity-header"] [aria-label*="Call" i] svg,
.fui-FluentProvider [data-tid="entity-header"] [aria-label*="Video" i] svg,
.fui-FluentProvider [data-tid="entity-header"] [aria-label*="Llamada" i] svg {
  color: #${normal_green} !important;
  fill: #${normal_green} !important;
}
.fui-FluentProvider [data-tid="entity-header"] button:hover svg {
  color: #${bright_cyan} !important;
  fill: #${bright_cyan} !important;
}

/* ── Message pane ── */
.fui-FluentProvider [data-tid="app-layout-area--main"],
.fui-FluentProvider [data-tid="message-pane-body"] {
  background-color: ${c_bg1} !important;
}

/* ── Compose box ── */
.fui-FluentProvider [data-tid="ckeditor"],
.fui-FluentProvider [data-tid="newMessage"] {
  background-color: transparent !important;
}

.fui-FluentProvider [data-tid="ckeditor"] [data-placeholder]::before,
.fui-FluentProvider [data-tid="ckeditor"] .ck-placeholder::before {
  color: ${c_fg4} !important;
}

.fui-FluentProvider [data-tid="newMessageCommands-send"],
.fui-FluentProvider [data-tid="newMessageCommands-send"] svg,
.fui-FluentProvider [data-tid="send-message-button"],
.fui-FluentProvider [data-tid="send-message-button"] svg,
.fui-FluentProvider [aria-label*="Send" i] svg,
.fui-FluentProvider [aria-label*="Enviar" i] svg {
  color: #${normal_green} !important;
  fill: #${normal_green} !important;
}
.fui-FluentProvider [data-tid="newMessageCommands-send"]:hover svg,
.fui-FluentProvider [data-tid="send-message-button"]:hover svg {
  color: #${bright_green} !important;
  fill: #${bright_green} !important;
}

/* ── Chat messages ── */
.fui-FluentProvider .fui-ChatMessage__body {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke2} !important;
  color: ${c_fg1} !important;
}

/* Message authors, timestamps, date dividers, links, mentions & code */
.fui-FluentProvider [data-tid="message-author-name"],
.fui-FluentProvider .fui-ChatMessage__author,
.fui-FluentProvider .fui-ChatMessage__author * {
  color: #${bright_magenta} !important;
}
.fui-FluentProvider [data-tid="message-pane-body"] time,
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="timestamp"],
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="edited"],
.fui-FluentProvider .fui-ChatMessage__timestamp,
.fui-FluentProvider .fui-ChatMyMessage__timestamp {
  color: #${theme_orange} !important;
}
.fui-FluentProvider [data-tid="message-divider"],
.fui-FluentProvider [data-tid="message-pane-body"] .fui-Divider {
  color: #${normal_yellow} !important;
}
.fui-FluentProvider [data-tid="message-pane-body"] a,
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="translate"],
.fui-FluentProvider [data-tid="message-pane-body"] button[aria-label*="Translate" i],
.fui-FluentProvider .fui-Link {
  color: #${bright_cyan} !important;
}
.fui-FluentProvider .fui-ChatMessage__body code,
.fui-FluentProvider .fui-ChatMessage__body pre {
  background-color: ${c_bg_rail} !important;
  color: #${normal_green} !important;
  border: 1px solid ${c_stroke2} !important;
}
.fui-FluentProvider .fui-ChatMessage__body [itemtype*="Mention"],
.fui-FluentProvider .fui-ChatMessage__body [data-tid*="mention"] {
  color: #${bright_yellow} !important;
  background-color: color-mix(in srgb, #${bright_yellow} 16%, transparent) !important;
}

/* Own sent messages: vivid theme accent bubble with crisp computed contrast */
.fui-FluentProvider .fui-ChatMyMessage__body {
  background-color: ${b_brand} !important;
  border: 1px solid ${b_brand_hover} !important;
  color: ${b_on_brand} !important;
  /* Teams paints own sent messages with a hardcoded purple gradient */
  background-image: none !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body,
.fui-FluentProvider .fui-ChatMyMessage__body * {
  color: ${b_on_brand} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body a,
.fui-FluentProvider .fui-ChatMyMessage__body:hover a {
  color: ${b_on_brand} !important;
  text-decoration: underline !important;
}

/* Hover state for received messages */
.fui-FluentProvider .fui-ChatMessage__body:hover {
  background-color: ${c_bg3} !important;
  border-color: ${b_brand} !important;
}
.fui-FluentProvider .fui-ChatMessage__body:hover * {
  color: ${c_fg1} !important;
}

/* Hover state for own sent messages */
.fui-FluentProvider .fui-ChatMyMessage__body:hover {
  background-color: ${b_brand_hover} !important;
  border-color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body:hover,
.fui-FluentProvider .fui-ChatMyMessage__body:hover * {
  color: ${b_on_brand} !important;
}

/* Reply/quote cards: explicit background + green accent bar so they pop cleanly */
.fui-FluentProvider [data-tid="quoted-reply-card"] {
  background-color: ${c_bg_rail} !important;
  border-left: 3px solid #${normal_green} !important;
}
.fui-FluentProvider [data-tid="quoted-reply-card"],
.fui-FluentProvider [data-tid="quoted-reply-card"] *,
.fui-FluentProvider [data-tid="quoted-reply-card"] [data-tid="quoted-reply-timestamp"],
.fui-FluentProvider [data-tid="quoted-reply-card"] [data-tid="quoted-reply-preview-content"],
.fui-FluentProvider [data-tid="quoted-reply-card"] .fui-StyledText {
  color: ${c_fg1} !important;
}

/* Reaction counts / pills + "More reactions" button */
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"],
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-button"] {
  background-color: ${c_bg2} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"] .fui-StyledText,
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"] * {
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-icon"],
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-icon"] * {
  fill: ${c_fg1} !important;
  color: ${c_fg1} !important;
}

/* ── Contact list / people rail ── */
.fui-FluentProvider [data-tid="people-pane"],
.fui-FluentProvider [data-testid="people-pane"],
.fui-FluentProvider [data-tid="contact-list"],
.fui-FluentProvider [data-tid="contactTile"],
.fui-FluentProvider [data-tid="contacts-container"],
.fui-FluentProvider [role="treeitem"] {
  color: ${c_fg1} !important;
}

/* Initials-only avatars (no photo) */
.fui-FluentProvider .fui-Avatar__icon {
  background-color: ${b_brand} !important;
  color: ${b_on_brand} !important;
}
.fui-FluentProvider .fui-Avatar__initials {
  color: ${b_on_brand} !important;
  background-color: transparent !important;
}

/* App bar / nav icons: preserve fill="none" bounding boxes while recoloring visible shapes */
.fui-FluentProvider [data-tid="app-bar-wrapper"] path:not([fill="none"]),
.fui-FluentProvider [data-tid="app-bar-wrapper"] ellipse:not([fill="none"]),
.fui-FluentProvider [data-tid="app-bar-wrapper"] circle:not([fill="none"]),
.fui-FluentProvider [data-tid="app-bar-wrapper"] rect:not([fill="none"]) {
  fill: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="app-bar-wrapper"] [fill*="mercury"],
.fui-FluentProvider [data-tid="app-bar-wrapper"] path[fill*="mercury"] {
  fill: ${b_brand} !important;
}

/* Primary buttons (brand background) vs compose toolbar buttons (neutral background) */
.fui-FluentProvider .fui-Button--primary,
.fui-FluentProvider button[class*="primary"] {
  color: ${b_on_brand} !important;
}
.fui-FluentProvider .fui-Button--primary:hover,
.fui-FluentProvider button[class*="primary"]:hover {
  background-color: ${b_brand_hover} !important;
  color: ${b_on_brand} !important;
}
.fui-FluentProvider [data-tid="compose"] button {
  color: ${c_fg2} !important;
}
.fui-FluentProvider [data-tid="compose"] button:hover {
  color: #${normal_yellow} !important;
}

/* Nav / icon buttons keep our brand accent instead of Teams purple */
.fui-FluentProvider [data-tid="app-bar-wrapper"] button:hover,
.fui-FluentProvider [data-tid="app-bar-wrapper"] [role="tab"]:hover {
  background-color: ${c_bg3} !important;
  color: ${b_brand_hover} !important;
}

/* Hover tokens for general brand interaction */
.fui-FluentProvider [data-tid="app-bar-wrapper"],
.fui-FluentProvider [data-tid="entity-header"] {
  --colorCompoundBrandForeground1: ${b_brand} !important;
  --colorCompoundBrandForeground1Hover: ${b_brand_hover} !important;
  --colorCompoundBrandStroke: ${b_compound_stroke} !important;
  --colorCompoundBrandStrokeHover: ${b_compound_stroke_hover} !important;
  --colorNeutralForeground2BrandHover: ${b_brand_hover} !important;
  --colorNeutralForeground3BrandHover: ${b_brand_hover} !important;
}

/* Scrollbar */
.fui-FluentProvider ::-webkit-scrollbar {
  width: 8px !important;
}
.fui-FluentProvider ::-webkit-scrollbar-track {
  background: ${c_bg1} !important;
}
.fui-FluentProvider ::-webkit-scrollbar-thumb {
  background-color: ${c_stroke2} !important;
  border-radius: 4px !important;
}
.fui-FluentProvider ::-webkit-scrollbar-thumb:hover {
  background-color: ${c_stroke1} !important;
}

/* ── Selection color ── */
::selection {
  background-color: ${b_brand} !important;
  color: ${b_on_brand} !important;
}

/* ── html/body fallback ── */
html:not([class*="V2"]),
body {
  background-color: ${c_bg1} !important;
}
CSSEOF

configure_teams_json() {
    local config_file="$1"
    local target_css="$2"

    if [[ ! -f "$config_file" ]]; then
        cat > "$config_file" << JSONEOF
{
  "customCSSLocation": "${target_css}"
}
JSONEOF
        return 0
    fi

    if command -v jq >/dev/null 2>&1; then
        local current_css
        current_css=$(jq -r '.customCSSLocation // empty' "$config_file" 2>/dev/null || true)
        if [[ -z "$current_css" || "$current_css" == */omarchy.css || "$current_css" == */teams-for-linux.css ]]; then
            local tmp_file
            tmp_file=$(mktemp)
            if jq --arg css "$target_css" '.customCSSLocation = $css' "$config_file" > "$tmp_file" 2>/dev/null; then
                mv "$tmp_file" "$config_file"
            else
                rm -f "$tmp_file"
                warning "Could not parse $config_file; set customCSSLocation to $target_css manually."
            fi
        fi
    elif command -v python3 >/dev/null 2>&1; then
        python3 - "$config_file" "$target_css" << 'PYEOF' || warning "Could not update $config_file; set customCSSLocation to $target_css manually."
import json, sys

cfg_path, target_css = sys.argv[1], sys.argv[2]
with open(cfg_path, "r", encoding="utf-8") as f:
    data = json.load(f)

if not isinstance(data, dict):
    sys.exit(1)

current = data.get("customCSSLocation") or ""
if not current or current.endswith("/omarchy.css") or current.endswith("/teams-for-linux.css"):
    data["customCSSLocation"] = target_css
    with open(cfg_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
        f.write("\n")
PYEOF
    fi
}

for teams_dir in "${teams_dirs[@]}"; do
    mkdir -p "$teams_dir"
    target_css="$teams_dir/omarchy.css"
    cp -f "$output_file" "$target_css"
    configure_teams_json "$teams_dir/config.json" "$target_css"
done

is_teams_in_call() {
    local teams_pids_regex=""
    local pids
    pids=$(pgrep -f "teams-for-linux" 2>/dev/null | tr '\n' '|' | sed 's/|$//')
    [[ -n "$pids" ]] && teams_pids_regex="^(${pids})$"

    # 1. Check active PipeWire/PulseAudio mic capture or playback owned by Teams
    if command -v pactl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        if pactl -f json list source-outputs 2>/dev/null | jq -e --arg pids "$teams_pids_regex" '
            any(.[]; (.corked == false) and (
                ((.properties["application.process.binary"] // "") | test("teams-for-linux"; "i")) or
                ((.properties["application.name"] // "") | test("teams"; "i")) or
                ($pids != "" and ((.properties["application.process.id"] // "") | test($pids)))
            ))
        ' >/dev/null 2>&1; then
            return 0
        fi

        if pactl -f json list sink-inputs 2>/dev/null | jq -e --arg pids "$teams_pids_regex" '
            any(.[]; (.corked == false) and (
                ((.properties["application.process.binary"] // "") | test("teams-for-linux"; "i")) or
                ((.properties["application.name"] // "") | test("teams"; "i")) or
                ($pids != "" and ((.properties["application.process.id"] // "") | test($pids)))
            ))
        ' >/dev/null 2>&1; then
            return 0
        fi
    fi

    # 2. Check active PipeWire camera/video input owned by Teams
    if command -v pw-dump >/dev/null 2>&1 && command -v jq >/dev/null 2>&1 && [[ -n "$teams_pids_regex" ]]; then
        if pw-dump 2>/dev/null | jq -e --arg pids "$teams_pids_regex" '
            any(.[]; .type == "PipeWire:Interface:Node" and
                (.info.props["media.class"] // "") == "Stream/Input/Video" and
                (.info.state // "") == "running" and
                (((.info.props["application.process.id"] // "") | tostring) | test($pids))
            )
        ' >/dev/null 2>&1; then
            return 0
        fi
    fi

    # 3. Check Hyprland windows: multiple Teams windows or meeting/call window title
    if command -v hyprctl >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        if hyprctl clients -j 2>/dev/null | jq -e '
            [ .[] | select((.class // "") | test("^teams-for-linux$"; "i")) ] as $wins |
            (($wins | length) > 1) or
            any($wins[]; (.title // "") | test("meeting|call|reuni[oó]n|llamada"; "i"))
        ' >/dev/null 2>&1; then
            return 0
        fi
    fi

    return 1
}

reload_teams_if_idle() {
    pgrep -x "teams-for-linux" >/dev/null 2>&1 || return 0

    if ! command -v hyprctl >/dev/null 2>&1 || ! command -v jq >/dev/null 2>&1; then
        require_restart "teams-for-linux"
        return 0
    fi

    local teams_addr
    teams_addr=$(hyprctl clients -j 2>/dev/null | jq -r '
        first(.[] | select((.class // "") | test("^teams-for-linux$"; "i")) | .address) // empty
    ')

    if [[ -z "$teams_addr" ]]; then
        require_restart "teams-for-linux"
        return 0
    fi

    if is_teams_in_call; then
        warning "Teams for Linux appears to be in a call/meeting; skipping auto-reload."
        require_restart "teams-for-linux"
        return 0
    fi

    local lua_cmd dispatch_result
    # Electron on Wayland ignores keyboard events when unfocused, so briefly
    # focus Teams, send Ctrl+R to the focused seat, and immediately restore focus.
    lua_cmd=$(printf 'local prev = hl.get_active_window(); local prev_addr = prev and prev.address or nil; local target = "address:%s"; local need_focus = (prev_addr ~= "%s"); if need_focus then hl.dispatch(hl.dsp.focus({ window = target })) end; hl.timer(function() hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "R", state = "down" })); hl.timer(function() hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "R", state = "up" })); if need_focus and prev_addr then hl.timer(function() hl.dispatch(hl.dsp.focus({ window = "address:" .. prev_addr })) end, { timeout = 50, type = "oneshot" }) end end, { timeout = 50, type = "oneshot" }) end, { timeout = need_focus and 80 or 10, type = "oneshot" }); return "ok"' "$teams_addr" "$teams_addr")

    dispatch_result=$(hyprctl repl "$lua_cmd" 2>/dev/null || true)
    if [[ "$dispatch_result" != "ok" ]]; then
        dispatch_result=$(hyprctl dispatch sendshortcut "CTRL, r, address:${teams_addr}" 2>/dev/null || true)
    fi

    if [[ "$dispatch_result" != "ok" ]]; then
        require_restart "teams-for-linux"
    fi
}

reload_teams_if_idle
success "Teams for Linux theme updated!"
exit 0
