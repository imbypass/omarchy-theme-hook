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

# Reuse Omarchy 4 semantic palette exported by theme-set, falling back to colors.toml when run standalone
theme_accent="${theme_accent:-$(extract_color "accent" || true)}"
theme_orange="${theme_orange:-$(extract_color "orange" "bright_yellow" "yellow" || true)}"
theme_dark_bg="${theme_dark_background:-$(extract_color "dark_background" || true)}"
theme_lighter_bg="${theme_lighter_background:-$(extract_color "lighter_background" || true)}"
theme_selection="${theme_selection:-$(extract_color "selection" "selection_background" || true)}"
theme_muted="${theme_muted:-$(extract_color "muted" || true)}"
theme_dark_fg="${theme_dark_foreground:-$(extract_color "dark_foreground" || true)}"
theme_bright_fg="${theme_bright_foreground:-$(extract_color "bright_foreground" || true)}"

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
magenta_lum=$(luminance "$normal_magenta")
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

if (( magenta_lum >= 128 )); then
    c_on_magenta="$darkest_color"
else
    c_on_magenta="$lightest_color"
fi

# Brand/accent derived shades from the theme's accent color
b_brand="#${theme_accent}"
b_brand_hover="color-mix(in srgb, ${b_brand} 82%, ${lightest_color})"
b_brand_pressed="color-mix(in srgb, ${b_brand} 82%, ${darkest_color})"
b_brand_bg2="color-mix(in srgb, ${b_brand} 24%, ${c_bg1})"
b_brand_bg3="color-mix(in srgb, ${b_brand} 16%, ${c_bg1})"
b_brand_bg4="color-mix(in srgb, ${b_brand} 10%, ${c_bg1})"
# Brand surfaces (--colorBrandBackground*) pair with c_fg1 text in Fluent UI v9 / Teams
# (e.g. in-app notification toasts and primary buttons), so guarantee strong contrast
# against c_fg1 whenever the theme's accent shares brightness polarity with foreground.
if (( bg_lum < fg_lum && brand_lum >= 128 )); then
    b_brand_surface="color-mix(in srgb, ${b_brand} 36%, ${c_bg1})"
    b_brand_surface_hover="color-mix(in srgb, ${b_brand} 48%, ${c_bg1})"
    b_brand_surface_pressed="color-mix(in srgb, ${b_brand} 26%, ${c_bg1})"
elif (( bg_lum >= fg_lum && brand_lum < 128 )); then
    b_brand_surface="color-mix(in srgb, ${b_brand} 22%, ${c_bg1})"
    b_brand_surface_hover="color-mix(in srgb, ${b_brand} 32%, ${c_bg1})"
    b_brand_surface_pressed="color-mix(in srgb, ${b_brand} 16%, ${c_bg1})"
else
    b_brand_surface="${b_brand}"
    b_brand_surface_hover="${b_brand_hover}"
    b_brand_surface_pressed="${b_brand_pressed}"
fi
b_brand_static="${b_brand_surface}"
# Own sent message bubble: exact pure theme magenta (#ad8ee6 in Tokyo Night, matching btop/terminal)
c_my_msg_bg="#${normal_magenta}"
c_my_msg_bg_hover="#${bright_magenta}"
b_compound_stroke="${b_brand_hover}"

# Follow the active Omarchy monospace system font for a crisp TUI aesthetic (OpenCode / Folio style)
omarchy_font=""
if command -v omarchy-font-current >/dev/null 2>&1; then
    omarchy_font=$(omarchy-font-current 2>/dev/null | head -n 1 || true)
fi
if [[ -n "$omarchy_font" ]]; then
    c_font_family="\"${omarchy_font}\", \"JetBrainsMono Nerd Font\", ui-monospace, monospace, \"Noto Color Emoji\""
else
    c_font_family="\"JetBrainsMono Nerd Font\", ui-monospace, monospace, \"Noto Color Emoji\""
fi
b_compound_stroke_hover="#${bright_white}"

mkdir -p "$(dirname "$output_file")"

cat > "$output_file" << CSSEOF
/* Omarchy theme for Teams for Linux — auto-generated, do not edit */

/* ── Fluent UI v9 design tokens ── */
.fui-FluentProvider {
  --colorNeutralBackground1: ${c_bg1} !important;
  --colorNeutralBackground2: ${c_bg2} !important;
  --colorNeutralBackground3: ${c_bg3} !important;
  --colorNeutralBackground4: ${c_bg_rail} !important;
  --colorNeutralBackground5: ${c_bg_rail} !important;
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
  --colorNeutralBackgroundInverted: ${c_bg3} !important;
  --colorNeutralBackgroundInvertedHover: ${c_bg4} !important;
  --colorNeutralBackgroundInvertedSelected: ${c_bg4} !important;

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
  --colorNeutralForegroundInverted: ${c_fg1} !important;
  --colorNeutralForegroundInvertedHover: ${c_fg1} !important;
  --colorNeutralForegroundInvertedSelected: ${c_fg1} !important;
  --colorNeutralForegroundOnBrand: ${c_fg1} !important;
  --colorNeutralForegroundStaticInverted: ${c_fg1} !important;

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
  --colorStrokeFocus1: ${c_bg1} !important;
  --colorStrokeFocus2: ${b_brand} !important;

  --colorBrandBackground: ${b_brand_surface} !important;
  --colorBrandBackgroundHover: ${b_brand_surface_hover} !important;
  --colorBrandBackgroundPressed: ${b_brand_surface_pressed} !important;
  --colorBrandBackgroundSelected: ${b_brand_surface_hover} !important;
  --colorBrandBackgroundDisabled: ${c_stroke_disabled} !important;
  --colorBrandBackground2: ${b_brand_bg2} !important;
  --colorBrandBackground2Hover: ${b_brand_bg2} !important;
  --colorBrandBackground2Pressed: ${b_brand_bg2} !important;
  --colorBrandBackground3Static: ${b_brand_bg3} !important;
  --colorBrandBackground4Static: ${b_brand_bg4} !important;
  --colorBrandBackgroundStatic: ${b_brand_surface} !important;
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
  --colorBrandForegroundOnLight: ${b_brand_surface} !important;
  --colorBrandForegroundOnLightHover: ${b_brand_surface_hover} !important;
  --colorBrandForegroundOnLightPressed: ${b_brand_surface_pressed} !important;
  --colorBrandForegroundOnLightSelected: ${b_brand_surface} !important;
  --colorBrandForegroundLink: ${b_brand} !important;
  --colorBrandForegroundLinkHover: ${b_brand_hover} !important;
  --colorBrandForegroundLinkPressed: ${b_brand_pressed} !important;
  --colorBrandForegroundLinkSelected: ${b_brand_hover} !important;

  --colorBrandStroke1: ${b_brand} !important;
  --colorBrandStroke2: ${b_brand_surface} !important;
  --colorBrandStroke2Hover: ${b_brand_surface_hover} !important;
  --colorBrandStroke2Pressed: ${b_brand_surface_pressed} !important;
  --colorBrandStroke2Contrast: ${b_brand_surface} !important;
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
  --colorTeamsBrand1: ${b_brand_surface} !important;
  --colorTeamsBrand1Hover: ${b_brand_surface_hover} !important;
  --colorTeamsBrand1Pressed: ${b_brand_surface_pressed} !important;
  --colorTeamsBrand1Selected: ${b_brand_surface} !important;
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

  /* Omarchy sharp squared geometry, compact TUI typography & flat surfaces */
  --fontFamilyBase: ${c_font_family} !important;
  --fontFamilyMonospace: ${c_font_family} !important;
  --fontFamilyNumeric: ${c_font_family} !important;

  /* Scale monospace down to match OpenCode / terminal density (monospace looks larger at 14px) */
  --fontSizeBase100: 10px !important;
  --fontSizeBase200: 11px !important;
  --fontSizeBase300: 12px !important;
  --fontSizeBase400: 13px !important;
  --fontSizeBase500: 14px !important;
  --fontSizeBase600: 16px !important;
  --lineHeightBase200: 15px !important;
  --lineHeightBase300: 17px !important;
  --lineHeightBase400: 19px !important;

  --borderRadiusNone: 0px !important;
  --borderRadiusSmall: 0px !important;
  --borderRadiusMedium: 0px !important;
  --borderRadiusLarge: 0px !important;
  --borderRadiusXLarge: 0px !important;

  --shadow2: none !important;
  --shadow4: none !important;
  --shadow8: none !important;
  --shadow16: none !important;
  --shadow28: none !important;
  --shadow64: none !important;
}

/* ── Omarchy TUI typography (compact OpenCode-style monospace rhythm) ── */
.fui-FluentProvider,
.fui-FluentProvider button,
.fui-FluentProvider input,
.fui-FluentProvider textarea,
.fui-FluentProvider [contenteditable="true"] {
  font-family: ${c_font_family} !important;
  font-variant-ligatures: contextual;
  letter-spacing: -0.02em;
  word-spacing: -0.08em;
}

/* ── Razor-sharp 0px squared geometry on all UI boxes (keep avatars, presence dots, switches & radios circular/pill) ── */
.fui-FluentProvider *:not(.fui-Avatar):not(.fui-Avatar *):not(.fui-PresenceBadge):not(.fui-PresenceBadge *):not(.fui-Switch):not(.fui-Switch *):not(.fui-Radio):not(.fui-Radio *):not([role="radio"]):not([role="radio"] *):not([role="switch"]):not([role="switch"] *):not([class*="Avatar"]):not([class*="avatar"]):not([class*="presence" i]):not([class*="Presence"]):not([class*="Status"]):not(img):not(svg):not(circle) {
  border-radius: 0px !important;
}

/* ── Title bar ── */
.fui-FluentProvider [data-tid="app-layout-area--title-bar"],
.fui-FluentProvider [data-tid="title-bar"],
.fui-FluentProvider [data-testid="titlebar"] {
  background-color: ${c_bg_rail} !important;
  border-bottom: 1px solid ${c_stroke2} !important;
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
.fui-FluentProvider [data-tid="app-layout-area--nav"] nav[aria-label] {
  background-color: ${c_bg_rail} !important;
}
.fui-FluentProvider [data-tid="app-layout-area--nav"] {
  border-right: 1px solid ${c_stroke2} !important;
}
/* Hide only the Teams brand logo and Copilot icons in the left navigation rail / overlay drawer
   (never match svg url(...) gradients, which Teams uses for hovered/active Fluent icons like Chat/People/Communities) */
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) .fui-NavDrawerHeader,
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [data-tid*="teams-logo" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [data-tid*="app-bar-logo" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [data-tid="app-bar-header"],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [data-tid*="copilot" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [aria-label*="Copilot" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [title*="Copilot" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [aria-label^="Microsoft Teams" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [title^="Microsoft Teams" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [aria-label="Teams" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [title="Teams" i],
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) :is(button, a, [role="tab"], [role="button"], [role="menuitem"]):not([aria-label*="Chat" i]):not([aria-label*="Meet" i]):not([aria-label*="Reun" i]):not([aria-label*="People" i]):not([aria-label*="Contact" i]):not([aria-label*="Communit" i]):not([aria-label*="Comunidad" i]):not([aria-label*="Calendar" i]):not([aria-label*="Activity" i]):not([aria-label*="Actividad" i]):not([aria-label*="Upgrade" i]):has(img:not(.fui-Avatar__image), svg [fill^="#"]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) header:has(img:not(.fui-Avatar__image), svg [fill^="#"]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:not(:has(button)):not(:has([role="tab"])):has(img:not(.fui-Avatar__image), svg [fill^="#"]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) li:has([aria-label*="Copilot" i], [title*="Copilot" i], [data-tid*="copilot" i], [aria-label^="Microsoft Teams" i], [title^="Microsoft Teams" i], [aria-label="Teams" i], [title="Teams" i], [data-tid*="teams-logo" i], [data-tid*="app-bar-logo" i], img:not(.fui-Avatar__image), svg [fill^="#"]):not(:has([aria-label*="Chat" i], [aria-label*="Meet" i], [aria-label*="People" i], [aria-label*="Communit" i], [aria-label*="Calendar" i], [aria-label*="Activity" i], [aria-label*="Upgrade" i])),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) [role="listitem"]:has([aria-label*="Copilot" i], [title*="Copilot" i], [data-tid*="copilot" i], [aria-label^="Microsoft Teams" i], [title^="Microsoft Teams" i], [aria-label="Teams" i], [title="Teams" i], [data-tid*="teams-logo" i], [data-tid*="app-bar-logo" i], img:not(.fui-Avatar__image), svg [fill^="#"]):not(:has([aria-label*="Chat" i], [aria-label*="Meet" i], [aria-label*="People" i], [aria-label*="Communit" i], [aria-label*="Calendar" i], [aria-label*="Activity" i], [aria-label*="Upgrade" i])),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type[aria-label*="Copilot" i]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type[title*="Copilot" i]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type[data-tid*="copilot" i]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type[aria-label^="Microsoft Teams" i]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type[aria-label="Teams" i]),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type:not([aria-label*="Chat" i]):not([aria-label*="Meet" i]):not([aria-label*="People" i]):not([aria-label*="Communit" i]):not([aria-label*="Calendar" i]):not([aria-label*="Activity" i]):not([aria-label*="Upgrade" i]) img:not(.fui-Avatar__image)),
.fui-FluentProvider :is([data-tid="app-layout-area--nav"], .fui-NavDrawer, .fui-DrawerSurface) div:has(> button:only-of-type:not([aria-label*="Chat" i]):not([aria-label*="Meet" i]):not([aria-label*="People" i]):not([aria-label*="Communit" i]):not([aria-label*="Calendar" i]):not([aria-label*="Activity" i]):not([aria-label*="Upgrade" i]) svg [fill^="#"]) {
  display: none !important;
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
/* Prevent parent tree sections (Favorites / Chats) from highlighting when hovering a child chat */
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"][aria-expanded],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"][aria-expanded]:hover,
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"][aria-expanded],
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"][aria-expanded]:hover,
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [role="treeitem"][aria-expanded],
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [role="treeitem"][aria-expanded]:hover {
  background-color: transparent !important;
}
/* Only highlight the individual leaf chat item on hover */
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="treeitem"]:not([aria-expanded]):not(:has([role="treeitem"])):not([aria-selected="true"]):hover,
.fui-FluentProvider [data-tid="sidebar"] [role="treeitem"]:not([aria-expanded]):not(:has([role="treeitem"])):not([aria-selected="true"]):hover,
.fui-FluentProvider [data-tid="app-layout-area--mid-nav"] [role="treeitem"]:not([aria-expanded]):not(:has([role="treeitem"])):not([aria-selected="true"]):hover,
.fui-FluentProvider [data-tid="chat-list-item"]:not([aria-selected="true"]):hover {
  background-color: ${c_bg3} !important;
}

/* Sidebar section headings (FAVORITES, CHATS — Folio/Disktree tracked uppercase), timestamps & filter chips */
.fui-FluentProvider [data-testid="simple-collab-rail"] h2,
.fui-FluentProvider [data-tid="sidebar"] h2,
.fui-FluentProvider [data-tid="chat-list-section-header"],
.fui-FluentProvider [data-testid="simple-collab-rail"] [role="button"][aria-expanded],
.fui-FluentProvider [data-tid="sidebar"] [role="button"][aria-expanded] {
  color: #${normal_cyan} !important;
  text-transform: uppercase !important;
  letter-spacing: 0.08em !important;
  font-size: 11px !important;
  font-weight: 600 !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] time,
.fui-FluentProvider [data-tid="sidebar"] time,
.fui-FluentProvider [data-testid="simple-collab-rail"] [data-tid*="timestamp"],
.fui-FluentProvider [data-tid="sidebar"] [data-tid*="timestamp"] {
  color: #${normal_yellow} !important;
  font-size: 11px !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] [data-tid="chat-pane-header"] button svg,
.fui-FluentProvider [data-tid="sidebar"] [data-tid="chat-pane-header"] button svg {
  color: ${b_brand} !important;
  fill: ${b_brand} !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] button[aria-pressed],
.fui-FluentProvider [data-tid="sidebar"] button[aria-pressed] {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke2} !important;
  color: ${c_fg2} !important;
  font-size: 11px !important;
  padding: 2px 8px !important;
  min-height: 22px !important;
}
.fui-FluentProvider [data-testid="simple-collab-rail"] button[aria-pressed="true"],
.fui-FluentProvider [data-tid="sidebar"] button[aria-pressed="true"] {
  background-color: ${b_brand_surface} !important;
  border-color: ${b_brand} !important;
  color: ${c_fg1} !important;
}

/* ── Search box, inputs, popovers, menus & floating reaction toolbar ── */
.fui-FluentProvider [data-tid="app-layout-area--title-bar"] [role="search"],
.fui-FluentProvider [data-tid="title-bar"] [role="search"],
.fui-FluentProvider [data-testid="titlebar"] [role="search"],
.fui-FluentProvider .fui-SearchBox,
.fui-FluentProvider .fui-Input {
  background-color: ${c_bg2} !important;
  border-color: ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="app-layout-area--title-bar"] [role="search"]:focus-within,
.fui-FluentProvider [data-tid="title-bar"] [role="search"]:focus-within,
.fui-FluentProvider [data-testid="titlebar"] [role="search"]:focus-within,
.fui-FluentProvider .fui-SearchBox:focus-within,
.fui-FluentProvider .fui-Input:focus-within {
  border-color: ${b_brand} !important;
}
/* Keep nested wrappers/inputs inside the search pill seamless (no inner rectangle or double border) */
.fui-FluentProvider [role="search"] .fui-SearchBox,
.fui-FluentProvider [role="search"] .fui-Input,
.fui-FluentProvider [role="search"] [role="combobox"],
.fui-FluentProvider [role="search"] [data-tid="AUTOSUGGEST_INPUT"],
.fui-FluentProvider [role="search"] input,
.fui-FluentProvider [role="search"] > div:not([role="listbox"]):not([role="menu"]):not([role="dialog"]),
.fui-FluentProvider [role="search"] > div:not([role="listbox"]):not([role="menu"]):not([role="dialog"]) > div:not([role="listbox"]):not([role="menu"]):not([role="dialog"]),
.fui-FluentProvider [role="search"] > span,
.fui-FluentProvider .fui-SearchBox .fui-Input,
.fui-FluentProvider .fui-SearchBox [role="combobox"],
.fui-FluentProvider .fui-SearchBox [data-tid="AUTOSUGGEST_INPUT"],
.fui-FluentProvider .fui-SearchBox input,
.fui-FluentProvider .fui-Input input,
.fui-FluentProvider [data-tid="AUTOSUGGEST_INPUT"],
.fui-FluentProvider [data-tid="AUTOSUGGEST_INPUT"] input {
  background-color: transparent !important;
  border: none !important;
  border-color: transparent !important;
  box-shadow: none !important;
  outline: none !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [role="search"] .fui-Input::after,
.fui-FluentProvider .fui-SearchBox .fui-Input::after {
  border-bottom: none !important;
  display: none !important;
}

.fui-FluentProvider .fui-MenuPopover,
.fui-FluentProvider [data-tid="message-actions-toolbar"],
.fui-FluentProvider [data-tid="reaction-picker-bar"] {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
/* Popovers (user profile / Live Persona hover cards, pickers) & dialogs:
   restore Fluent UI v9 dark-mode surface hierarchy so elevated card sections (c_bg2)
   sit cleanly on darker canvas/recessed bands (c_bg1 / c_bg_rail) with zero muddy gray clashes */
.fui-FluentProvider .fui-PopoverSurface:not(.fui-MenuPopover),
.fui-FluentProvider .fui-DialogSurface,
.fui-FluentProvider .ms-Callout,
.fui-FluentProvider [role="dialog"]:has(a[href^="mailto:"]) {
  background-color: ${c_bg1} !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-PopoverSurface:not(.fui-MenuPopover),
.fui-FluentProvider .fui-PopoverSurface:not(.fui-MenuPopover) .fui-FluentProvider,
.fui-FluentProvider .fui-DialogSurface,
.fui-FluentProvider .fui-DialogSurface .fui-FluentProvider,
.fui-FluentProvider .ms-Callout,
.fui-FluentProvider .ms-Callout .fui-FluentProvider,
.fui-FluentProvider .ms-Layer .fui-FluentProvider,
.fui-FluentProvider [role="dialog"] .fui-FluentProvider,
.fui-FluentProvider [role="dialog"]:has(a[href^="mailto:"]),
.fui-FluentProvider [data-portal-node="true"]:has(.fui-Avatar):not(:has([data-tid="chat-pane-list"])),
.fui-FluentProvider [data-portal-node="true"]:has(.fui-Avatar):not(:has([data-tid="chat-pane-list"])) .fui-FluentProvider,
.fui-FluentProvider [data-tid*="lpc" i],
.fui-FluentProvider [data-tid*="lpc" i] .fui-FluentProvider,
.fui-FluentProvider [class*="lpc" i],
.fui-FluentProvider [class*="lpc" i] .fui-FluentProvider,
.fui-FluentProvider [data-tid*="persona" i],
.fui-FluentProvider [data-tid*="persona" i] .fui-FluentProvider,
.fui-FluentProvider [data-tid*="profile-card" i],
.fui-FluentProvider [data-tid*="profile-card" i] .fui-FluentProvider,
.fui-FluentProvider [aria-label*="Profile card" i],
.fui-FluentProvider [aria-label*="Profile card" i] .fui-FluentProvider,
.fui-FluentProvider [aria-label*="Tarjeta de perfil" i],
.fui-FluentProvider [aria-label*="Tarjeta de perfil" i] .fui-FluentProvider,
.fui-PopoverSurface:not(.fui-MenuPopover) .fui-FluentProvider,
[data-portal-node="true"]:has(.fui-Avatar) .fui-FluentProvider,
body > div:has(.fui-Avatar):not(:has([data-tid="app-layout-area--main"])),
body > div:has(.fui-Avatar):not(:has([data-tid="app-layout-area--main"])) .fui-FluentProvider,
.ms-Callout .fui-FluentProvider,
.ms-Layer .fui-FluentProvider {
  --colorNeutralBackground1: ${c_bg2} !important;
  --colorNeutralBackground1Hover: ${c_bg3} !important;
  --colorNeutralBackground1Pressed: ${c_bg4} !important;
  --colorNeutralBackground2: ${c_bg1} !important;
  --colorNeutralBackground2Hover: ${c_bg2} !important;
  --colorNeutralBackground3: ${c_bg1} !important;
  --colorNeutralBackground4: ${c_bg_rail} !important;
  --colorNeutralBackground5: ${c_bg_rail} !important;
  --colorNeutralBackground6: ${c_bg3} !important;
  --colorNeutralBackgroundStatic: ${c_bg2} !important;
  --colorNeutralStroke2: ${c_stroke2} !important;
}
.fui-FluentProvider .fui-PopoverSurface:not(.fui-MenuPopover) .fui-PopoverSurface {
  border: none !important;
}
/* Override Microsoft Live Persona Card's hardcoded #292929 dark-gray bands inside floating profile portals
   (exclude main/sidebar/nav/titlebar trees and empty anchor/beak/trigger overlays over sidebar avatars) */
:is([data-portal-node="true"], .fui-FluentProvider > div:not([data-tid]), body > div):has(.fui-Avatar):not(:has([data-tid="app-layout-area--main"])):not(:has([data-tid="app-layout-area--mid-nav"])):not(:has([data-tid="app-layout-area--nav"])):not(:has([data-tid="app-layout-area--title-bar"])):not(:has(.fui-MenuPopover)) :is([role="dialog"], [role="region"], .fui-PopoverSurface, .ms-Callout, .ms-Callout-main, section, article, [class*="card" i], [class*="lpc" i], [class*="surface" i]):not(:empty):not([class*="beak" i]):not([class*="trigger" i]):not([class*="target" i]):not([class*="overlay" i]),
:is([data-portal-node="true"], .fui-FluentProvider > div:not([data-tid]), body > div):has(.fui-Avatar):not(:has([data-tid="app-layout-area--main"])):not(:has([data-tid="app-layout-area--mid-nav"])):not(:has([data-tid="app-layout-area--nav"])):not(:has([data-tid="app-layout-area--title-bar"])):not(:has(.fui-MenuPopover)) :is([role="dialog"], [role="region"], .fui-PopoverSurface, .ms-Callout, .ms-Callout-main, section, article, [class*="card" i], [class*="lpc" i]) div:not(:empty):not(.fui-Avatar):not(.fui-Avatar *):not([role="button"]):not([role="menuitem"]):not([class*="Avatar"]):not([class*="presence" i]):not([class*="Presence"]):not([class*="linkedin" i]):not([class*="beak" i]):not([class*="trigger" i]):not([class*="target" i]):not([class*="overlay" i]) {
  background-color: ${c_bg1} !important;
  border-color: ${c_stroke2} !important;
}
:is([data-portal-node="true"], .fui-FluentProvider > div:not([data-tid]), body > div):has(.fui-Avatar):not(:has([data-tid="app-layout-area--main"])):not(:has([data-tid="app-layout-area--mid-nav"])):not(:has([data-tid="app-layout-area--nav"])):not(:has([data-tid="app-layout-area--title-bar"])):not(:has(.fui-MenuPopover)) :is([role="dialog"], [role="region"], .fui-PopoverSurface, .ms-Callout) :is(button, [role="button"]):hover {
  background-color: ${c_bg3} !important;
}
/* Clean single-frame popup menus (no nested double borders, no dark inset item boxes, no harsh white focus ring) */
.fui-FluentProvider .fui-MenuPopover {
  padding: 4px !important;
}
.fui-FluentProvider .fui-MenuList,
.fui-FluentProvider .fui-PopoverSurface [role="menu"],
.fui-FluentProvider .fui-MenuPopover [role="menu"],
.fui-FluentProvider .fui-MenuGroup,
.fui-FluentProvider [role="menu"] [role="group"] {
  background-color: transparent !important;
  border: none !important;
  box-shadow: none !important;
  padding: 0 !important;
}
.fui-FluentProvider .fui-MenuItem,
.fui-FluentProvider .fui-MenuItemLink,
.fui-FluentProvider .fui-MenuItemCheckbox,
.fui-FluentProvider .fui-MenuItemRadio,
.fui-FluentProvider [role="menu"] [role="menuitem"],
.fui-FluentProvider [role="menu"] [role="menuitemcheckbox"],
.fui-FluentProvider [role="menu"] [role="menuitemradio"] {
  background-color: transparent !important;
  border: none !important;
  outline: none !important;
  box-shadow: none !important;
  color: ${c_fg1} !important;
  padding: 6px 10px !important;
  min-height: 30px !important;
}
.fui-FluentProvider .fui-MenuItem::after,
.fui-FluentProvider .fui-MenuItemLink::after,
.fui-FluentProvider .fui-MenuItemCheckbox::after,
.fui-FluentProvider .fui-MenuItemRadio::after,
.fui-FluentProvider [role="menu"] [role="menuitem"]::after,
.fui-FluentProvider [role="menu"] [role="menuitemcheckbox"]::after,
.fui-FluentProvider [role="menu"] [role="menuitemradio"]::after {
  border-color: transparent !important;
  box-shadow: none !important;
}
.fui-FluentProvider .fui-MenuItem:hover,
.fui-FluentProvider .fui-MenuItem:focus-visible,
.fui-FluentProvider .fui-MenuItem[data-fui-focus-visible],
.fui-FluentProvider .fui-MenuItem[aria-expanded="true"],
.fui-FluentProvider .fui-MenuItemLink:hover,
.fui-FluentProvider .fui-MenuItemLink:focus-visible,
.fui-FluentProvider .fui-MenuItemCheckbox:hover,
.fui-FluentProvider .fui-MenuItemCheckbox:focus-visible,
.fui-FluentProvider .fui-MenuItemRadio:hover,
.fui-FluentProvider .fui-MenuItemRadio:focus-visible,
.fui-FluentProvider [role="menu"] [role="menuitem"]:hover,
.fui-FluentProvider [role="menu"] [role="menuitem"]:focus-visible,
.fui-FluentProvider [role="menu"] [role="menuitem"][aria-expanded="true"],
.fui-FluentProvider [role="menu"] [role="menuitemcheckbox"]:hover,
.fui-FluentProvider [role="menu"] [role="menuitemradio"]:hover {
  background-color: ${c_bg3} !important;
  box-shadow: inset 2px 0 0 ${b_brand} !important;
  color: ${c_fg1} !important;
  outline: none !important;
}
.fui-FluentProvider .fui-MenuItem__icon,
.fui-FluentProvider [role="menu"] [role="menuitem"] > span:first-child {
  color: ${c_fg2} !important;
}
.fui-FluentProvider .fui-MenuItem:hover .fui-MenuItem__icon,
.fui-FluentProvider .fui-MenuItem:focus-visible .fui-MenuItem__icon,
.fui-FluentProvider .fui-MenuItem[aria-expanded="true"] .fui-MenuItem__icon {
  color: ${b_brand} !important;
}
.fui-FluentProvider .fui-MenuItem__secondaryContent,
.fui-FluentProvider .fui-MenuItem__submenuIndicator {
  color: ${c_fg3} !important;
  font-size: 11px !important;
}
.fui-FluentProvider .fui-MenuDivider,
.fui-FluentProvider [role="menu"] [role="separator"] {
  background-color: ${c_stroke2} !important;
  border-color: ${c_stroke2} !important;
  margin: 4px 0 !important;
}
/* Hide the "Upgrade" upsell item (and its trailing divider) in the top-right Settings & more menu */
.fui-FluentProvider :is(.fui-MenuPopover, .fui-MenuList, [role="menu"]) :is(.fui-MenuItem, .fui-MenuItemLink, [role="menuitem"]):is([data-tid*="upgrade" i], [data-tid*="upsell" i], [data-tid*="freemium" i], [data-tid*="buy" i], [id*="upgrade" i], [id*="upsell" i], [aria-label*="Upgrade" i], [title*="Upgrade" i], [aria-label*="Actualizar" i], [aria-label*="Mejorar" i], [href*="upgrade" i], [href*="compare-plans" i]),
.fui-FluentProvider :is(.fui-MenuPopover, .fui-MenuList, [role="menu"]) :is(.fui-MenuItem, .fui-MenuItemLink, [role="menuitem"]):is([data-tid*="upgrade" i], [data-tid*="upsell" i], [data-tid*="freemium" i], [data-tid*="buy" i], [id*="upgrade" i], [id*="upsell" i], [aria-label*="Upgrade" i], [title*="Upgrade" i], [aria-label*="Actualizar" i], [aria-label*="Mejorar" i], [href*="upgrade" i], [href*="compare-plans" i]) + :is(.fui-MenuDivider, [role="separator"]),
.fui-FluentProvider :is(.fui-MenuList, [role="menu"]):has(.fui-MenuItem__secondaryContent):has(.fui-MenuItem__submenuIndicator):has(.fui-MenuDivider, [role="separator"]) > :first-child:not(:has(.fui-MenuItem__secondaryContent)),
.fui-FluentProvider :is(.fui-MenuList, [role="menu"]):has(.fui-MenuItem__secondaryContent):has(.fui-MenuItem__submenuIndicator):has(.fui-MenuDivider, [role="separator"]) > :first-child:not(:has(.fui-MenuItem__secondaryContent)) + :is(.fui-MenuDivider, [role="separator"]) {
  display: none !important;
}

/* ── Settings page, breadcrumbs, vertical tabs, cards, dropdowns, switches & tags ── */
/* Restore Fluent UI v9 dark-mode surface hierarchy inside Settings:
   Background1 (elevated cards) > Background2 (page canvas) > Background3/4 (nav rail) */
.fui-FluentProvider [data-tid*="settings" i],
.fui-FluentProvider [data-tid="app-layout-area--main"]:has([role="tablist"][aria-orientation="vertical"]) {
  --colorNeutralBackground1: ${c_bg2} !important;
  --colorNeutralBackground1Hover: ${c_bg3} !important;
  --colorNeutralBackground1Pressed: ${c_bg4} !important;
  --colorNeutralBackground2: ${c_bg1} !important;
  --colorNeutralBackground2Hover: ${c_bg2} !important;
  --colorNeutralBackground3: ${c_bg_rail} !important;
  --colorNeutralBackground4: ${c_bg_rail} !important;
}
.fui-FluentProvider .fui-Breadcrumb,
.fui-FluentProvider .fui-Breadcrumb *,
.fui-FluentProvider [data-tid="app-layout-area--main"] nav[aria-label],
.fui-FluentProvider [data-tid="app-layout-area--main"] nav[aria-label] *,
.fui-FluentProvider [data-tid*="settings" i] [aria-current="page"],
.fui-FluentProvider [data-tid*="settings" i] [aria-current="true"] {
  background-color: transparent !important;
  border: none !important;
  box-shadow: none !important;
  color: ${c_fg1} !important;
}
/* Settings left navigation rail (matches chat sidebar surface + active accent stripe) */
.fui-FluentProvider [data-tid="settings-nav"],
.fui-FluentProvider [data-tid="settings-sidebar"],
.fui-FluentProvider [data-tid="settings-navigation"],
.fui-FluentProvider [data-tid="app-layout-area--main"]:has([role="tablist"][aria-orientation="vertical"]) div:has([role="tablist"][aria-orientation="vertical"]):not(:has([role="tabpanel"])):not(:has([aria-current="page"])) {
  background-color: ${c_bg_rail} !important;
}
.fui-FluentProvider [data-tid="app-layout-area--main"]:has([role="tablist"][aria-orientation="vertical"]) > div > div:has([role="tablist"][aria-orientation="vertical"]):not(:has([role="tabpanel"])):not(:has([aria-current="page"])),
.fui-FluentProvider [data-tid="settings-nav"],
.fui-FluentProvider [data-tid="settings-sidebar"] {
  border-right: 1px solid ${c_stroke2} !important;
}
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"],
.fui-FluentProvider [data-tid*="settings" i] [role="tab"] {
  background-color: transparent !important;
  border: none !important;
  color: ${c_fg2} !important;
}
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"]:hover,
.fui-FluentProvider [data-tid*="settings" i] [role="tab"]:hover {
  background-color: ${c_bg2} !important;
  border: none !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"][aria-selected="true"],
.fui-FluentProvider [data-tid*="settings" i] [role="tab"][aria-selected="true"] {
  background-color: color-mix(in srgb, ${b_brand} 20%, ${c_bg2}) !important;
  border: none !important;
  box-shadow: inset 3px 0 0 ${b_brand} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"][aria-selected="true"]::before,
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"][aria-selected="true"]::after,
.fui-FluentProvider [data-tid*="settings" i] [role="tab"][aria-selected="true"]::before,
.fui-FluentProvider [data-tid*="settings" i] [role="tab"][aria-selected="true"]::after {
  border-color: transparent !important;
  background-color: transparent !important;
}
.fui-FluentProvider [role="tablist"][aria-orientation="vertical"] [role="tab"][aria-selected="true"] svg,
.fui-FluentProvider [data-tid*="settings" i] [role="tab"][aria-selected="true"] svg {
  color: ${b_brand} !important;
}

/* Elevated Settings & Fluent cards (distinct c_bg2 surface on c_bg1 canvas) */
.fui-FluentProvider .fui-Card,
.fui-FluentProvider [data-tid*="settings-section" i],
.fui-FluentProvider [data-tid*="settings-card" i],
.fui-FluentProvider [role="tabpanel"] > div > section,
.fui-FluentProvider [role="tabpanel"] > div > div > section,
.fui-FluentProvider [role="tabpanel"] [role="region"]:not([role="tabpanel"] [role="region"] [role="region"]) {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke2} !important;
  color: ${c_fg1} !important;
}

/* Recessed dropdowns, comboboxes & selects inside cards (no double underline or nested box) */
.fui-FluentProvider .fui-Dropdown,
.fui-FluentProvider .fui-Combobox,
.fui-FluentProvider .fui-Select,
.fui-FluentProvider [data-tid*="settings" i] [role="combobox"] {
  background-color: ${c_bg1} !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Dropdown:hover,
.fui-FluentProvider .fui-Dropdown:focus-within,
.fui-FluentProvider .fui-Combobox:hover,
.fui-FluentProvider .fui-Combobox:focus-within,
.fui-FluentProvider .fui-Select:hover,
.fui-FluentProvider .fui-Select:focus-within,
.fui-FluentProvider [data-tid*="settings" i] [role="combobox"]:hover,
.fui-FluentProvider [data-tid*="settings" i] [role="combobox"]:focus-within {
  border-color: ${b_brand} !important;
}
.fui-FluentProvider .fui-Dropdown::after,
.fui-FluentProvider .fui-Combobox::after,
.fui-FluentProvider .fui-Select::after {
  display: none !important;
}
.fui-FluentProvider .fui-Dropdown__button,
.fui-FluentProvider .fui-Combobox__input,
.fui-FluentProvider .fui-Select__select,
.fui-FluentProvider [data-tid*="settings" i] [role="combobox"] input,
.fui-FluentProvider [data-tid*="settings" i] .fui-Combobox [role="combobox"],
.fui-FluentProvider [data-tid*="settings" i] .fui-Dropdown [role="combobox"] {
  background-color: transparent !important;
  border: none !important;
  box-shadow: none !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Listbox,
.fui-FluentProvider [role="listbox"] {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke1} !important;
  padding: 4px !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-PopoverSurface .fui-Listbox,
.fui-FluentProvider .fui-PopoverSurface [role="listbox"] {
  background-color: transparent !important;
  border: none !important;
  padding: 0 !important;
}
.fui-FluentProvider .fui-Option,
.fui-FluentProvider [role="listbox"] [role="option"] {
  background-color: transparent !important;
  border: none !important;
  color: ${c_fg1} !important;
  padding: 6px 10px !important;
}
.fui-FluentProvider .fui-Option:hover,
.fui-FluentProvider .fui-Option[aria-selected="true"],
.fui-FluentProvider [role="listbox"] [role="option"]:hover,
.fui-FluentProvider [role="listbox"] [role="option"][aria-selected="true"] {
  background-color: ${c_bg3} !important;
  box-shadow: inset 2px 0 0 ${b_brand} !important;
}

/* Tags / chips (e.g. "English" in Translation settings) */
.fui-FluentProvider .fui-Tag,
.fui-FluentProvider .fui-InteractionTag {
  background-color: color-mix(in srgb, ${b_brand} 16%, ${c_bg3}) !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-InteractionTagPrimary,
.fui-FluentProvider .fui-InteractionTagSecondary {
  background-color: transparent !important;
  border: none !important;
  color: ${c_fg1} !important;
}

/* Pill switches & circular radios (keep track/knob geometry cohesive) */
.fui-FluentProvider .fui-Switch__indicator {
  border-radius: 999px !important;
  border-color: ${c_stroke1} !important;
}
.fui-FluentProvider .fui-Switch__input:checked ~ .fui-Switch__indicator {
  background-color: ${b_brand} !important;
  border-color: ${b_brand} !important;
  color: ${b_on_brand} !important;
}
.fui-FluentProvider .fui-Radio__indicator {
  border-radius: 50% !important;
}

/* Standard secondary buttons inside Settings cards & dialogs */
.fui-FluentProvider .fui-Card .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent),
.fui-FluentProvider [role="tabpanel"] .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent),
.fui-FluentProvider .fui-DialogSurface .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent) {
  background-color: ${c_bg1} !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Card .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent):hover,
.fui-FluentProvider [role="tabpanel"] .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent):hover,
.fui-FluentProvider .fui-DialogSurface .fui-Button:not(.fui-Button--primary):not(.fui-Button--subtle):not(.fui-Button--transparent):hover {
  background-color: ${c_bg3} !important;
  border-color: ${b_brand} !important;
}
.fui-FluentProvider .fui-Tooltip__content,
.fui-FluentProvider [role="tooltip"] {
  background-color: ${c_bg3} !important;
  border: 1px solid ${c_stroke1} !important;
  color: ${c_fg1} !important;
  pointer-events: none !important;
}

/* Keep all input & quick-reply placeholders legible on dark/light surfaces */
.fui-FluentProvider input::placeholder,
.fui-FluentProvider textarea::placeholder {
  color: ${c_fg3} !important;
  opacity: 1 !important;
}

/* In-app toast notifications (only visible non-empty cards, never empty toast containers) */
.fui-FluentProvider .fui-Toast:not(:empty),
.fui-FluentProvider [data-tid="toast-card"]:not(:empty),
.fui-FluentProvider [data-tid="notification-toast"]:not(:empty),
.fui-FluentProvider [data-tid="chat-notification-toast"]:not(:empty),
.fui-FluentProvider [data-tid="activity-toast"]:not(:empty),
.fui-FluentProvider [data-tid="banner-notification"]:not(:empty),
.fui-FluentProvider [role="alert"]:not(:empty):has(button),
.fui-FluentProvider [role="alertdialog"]:not(:empty):has(button),
.fui-FluentProvider [role="status"]:not(:empty):has(button),
.fui-FluentProvider [role="dialog"]:not(:empty):has(input[placeholder*="reply" i], input[placeholder*="respuesta" i]) {
  background-color: ${b_brand_surface} !important;
  border: 1px solid ${b_brand} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Toast:not(:empty) *:not(svg):not(path),
.fui-FluentProvider [data-tid="toast-card"]:not(:empty) *:not(svg):not(path),
.fui-FluentProvider [data-tid="notification-toast"]:not(:empty) *:not(svg):not(path),
.fui-FluentProvider [data-tid="chat-notification-toast"]:not(:empty) *:not(svg):not(path),
.fui-FluentProvider [data-tid="activity-toast"]:not(:empty) *:not(svg):not(path),
.fui-FluentProvider [role="alert"]:not(:empty):has(button) *:not(svg):not(path),
.fui-FluentProvider [role="alertdialog"]:not(:empty):has(button) *:not(svg):not(path),
.fui-FluentProvider [role="status"]:not(:empty):has(button) *:not(svg):not(path) {
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Toast input,
.fui-FluentProvider .fui-Toast textarea,
.fui-FluentProvider [data-tid*="quick-reply" i] input,
.fui-FluentProvider [role="alert"]:has(button) input,
.fui-FluentProvider [role="status"]:has(button) input {
  background-color: ${c_bg1} !important;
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
  color: ${b_brand} !important;
  fill: ${b_brand} !important;
}
.fui-FluentProvider [data-tid="entity-header"] button:hover svg {
  color: #${bright_blue} !important;
  fill: #${bright_blue} !important;
}

/* ── Message pane ── */
.fui-FluentProvider [data-tid="app-layout-area--main"],
.fui-FluentProvider [data-tid="message-pane-body"] {
  background-color: ${c_bg1} !important;
}
.fui-FluentProvider [data-tid="message-pane-body"],
.fui-FluentProvider [data-tid="chat-pane-list"] {
  padding-bottom: 16px !important;
}

/* ── Compose box (compact footer + single uniform OpenCode prompt bar matching received messages) ── */
.fui-FluentProvider [data-tid="message-pane-footer"],
.fui-FluentProvider [data-tid="chat-pane-compose-message-footer"],
.fui-FluentProvider [data-tid="compose"] {
  background-color: transparent !important;
  background-image: none !important;
  padding-top: 4px !important;
  padding-bottom: 6px !important;
  margin-top: 0 !important;
  margin-bottom: 0 !important;
  min-height: 0 !important;
}
/* Outer compose bar wrapping BOTH the text area and the right-side action icons */
.fui-FluentProvider div:not([data-tid="app-layout-area--main"]):not([data-tid="message-pane-body"]):not([data-tid="message-pane-footer"]):not([data-tid="chat-pane-compose-message-footer"]):not([data-tid="compose"]):not(:has([data-tid="chat-pane-message"])):has(> div > [data-tid="ckeditor"]):has([data-tid="newMessageCommands-send"], [data-tid="send-message-button"], [aria-label*="Send" i], [aria-label*="Enviar" i]) {
  background-color: ${c_bg2} !important;
  border: 1px solid ${c_stroke2} !important;
  border-left: 3px solid #${normal_magenta} !important;
  padding: 0 !important;
  min-height: 36px !important;
}
.fui-FluentProvider div:not([data-tid="app-layout-area--main"]):not([data-tid="message-pane-body"]):not([data-tid="message-pane-footer"]):not([data-tid="chat-pane-compose-message-footer"]):not([data-tid="compose"]):not(:has([data-tid="chat-pane-message"])):has(> div > [data-tid="ckeditor"]):has([data-tid="newMessageCommands-send"], [data-tid="send-message-button"], [aria-label*="Send" i], [aria-label*="Enviar" i]):focus-within {
  border-color: ${c_stroke1} !important;
  border-left-color: ${b_brand} !important;
}
/* Keep inner editor wrapper seamless inside the single uniform compose bar */
.fui-FluentProvider div:has(> [data-tid="ckeditor"]):not(:has([data-tid="newMessageCommands-send"], [data-tid="send-message-button"])),
.fui-FluentProvider [data-tid="ckeditor"],
.fui-FluentProvider [data-tid="newMessage"] {
  background-color: transparent !important;
  border: none !important;
  box-shadow: none !important;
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
  color: ${b_brand} !important;
  fill: ${b_brand} !important;
}
.fui-FluentProvider [data-tid="newMessageCommands-send"]:hover svg,
.fui-FluentProvider [data-tid="send-message-button"]:hover svg {
  color: #${bright_blue} !important;
  fill: #${bright_blue} !important;
}

/* ── Chat messages (compact, consistently spaced TUI blocks) ── */
/* Let Teams' own background-color (--colorNeutralBackground2) style received text bubbles
   so standalone jumbo emojis, stickers, and GIFs remain transparent without a forced box. */
.fui-FluentProvider .fui-ChatMessage__body {
  border: none !important;
  border-left: 2px solid #${normal_cyan} !important;
  color: ${c_fg1} !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  padding: 6px 10px !important;
  margin-top: 2px !important;
  margin-bottom: 0px !important;
  width: min(520px, 38vw) !important;
  min-width: min(520px, 38vw) !important;
  max-width: min(520px, 38vw) !important;
  box-sizing: border-box !important;
}
/* Preserve Teams' native horizontal alignment on first + continuation messages across
   group chats, 1-on-1 chats, half-screen and fullscreen (never override margin-left or
   change .fui-ChatMessage__avatar away from Teams' native out-of-flow positioning) */
.fui-FluentProvider [data-tid="message-pane-body"]:has(.fui-ChatMessage__avatar) .fui-ChatMessage:has(.fui-ChatMessage__avatar) .fui-ChatMessage__body {
  margin-top: 6px !important;
}
.fui-FluentProvider [data-tid="message-pane-body"]:has(.fui-ChatMessage__avatar) .fui-ChatMessage:not(:has(.fui-ChatMessage__avatar)) .fui-ChatMessage__body {
  margin-top: -3px !important;
  padding-top: 3px !important;
}
.fui-FluentProvider .fui-ChatMessage:has(.fui-ChatMessage__avatar) .fui-ChatMessage__author:not(:has([data-tid="message-author-name"])),
.fui-FluentProvider .fui-ChatMessage:has(.fui-ChatMessage__avatar) [data-tid="message-author-name"]:not([data-tid="quoted-reply-card"] *),
.fui-FluentProvider [data-tid="chat-pane-item"]:has(.fui-ChatMessage__avatar) [data-tid="message-author-name"]:not([data-tid="quoted-reply-card"] *) {
  display: inline-block !important;
  padding-left: 30px !important;
  margin-bottom: 2px !important;
}
/* 1-on-1 chats hide message avatars only at narrower window widths (<=1120px) and show them
   again in fullscreen (>1120px); remove the 30px author indent ONLY when avatars are hidden */
@media (max-width: 1120px) {
  .fui-FluentProvider:has([data-tid="entity-header"] [aria-label*="Available" i], [data-tid="entity-header"] [aria-label*="Disponible" i], [data-tid="entity-header"] [aria-label*="Online" i], [data-tid="entity-header"] [aria-label*="En línea" i], [data-tid="entity-header"] [aria-label*="Away" i], [data-tid="entity-header"] [aria-label*="Ausente" i], [data-tid="entity-header"] [aria-label*="Be right back" i], [data-tid="entity-header"] [aria-label*="Busy" i], [data-tid="entity-header"] [aria-label*="Ocupad" i], [data-tid="entity-header"] [aria-label*="Do not disturb" i], [data-tid="entity-header"] [aria-label*="No molestar" i], [data-tid="entity-header"] [aria-label*="In a call" i], [data-tid="entity-header"] [aria-label*="In a meeting" i], [data-tid="entity-header"] [aria-label*="Out of office" i], [data-tid="entity-header"] [aria-label*="Offline" i], [data-tid="entity-header"] [aria-label*="Desconectad" i], [data-tid="entity-header"] [aria-label*="Unknown" i]) [data-tid="message-pane-body"] .fui-ChatMessage :is(.fui-ChatMessage__author, [data-tid="message-author-name"]):not([data-tid="quoted-reply-card"] *),
  .fui-FluentProvider:has([data-tid="entity-header"] [aria-label*="Available" i], [data-tid="entity-header"] [aria-label*="Disponible" i], [data-tid="entity-header"] [aria-label*="Online" i], [data-tid="entity-header"] [aria-label*="En línea" i], [data-tid="entity-header"] [aria-label*="Away" i], [data-tid="entity-header"] [aria-label*="Ausente" i], [data-tid="entity-header"] [aria-label*="Be right back" i], [data-tid="entity-header"] [aria-label*="Busy" i], [data-tid="entity-header"] [aria-label*="Ocupad" i], [data-tid="entity-header"] [aria-label*="Do not disturb" i], [data-tid="entity-header"] [aria-label*="No molestar" i], [data-tid="entity-header"] [aria-label*="In a call" i], [data-tid="entity-header"] [aria-label*="In a meeting" i], [data-tid="entity-header"] [aria-label*="Out of office" i], [data-tid="entity-header"] [aria-label*="Offline" i], [data-tid="entity-header"] [aria-label*="Desconectad" i], [data-tid="entity-header"] [aria-label*="Unknown" i]) [data-tid="chat-pane-item"] [data-tid="message-author-name"]:not([data-tid="quoted-reply-card"] *) {
    padding-left: 0 !important;
  }
  .fui-FluentProvider:has([data-tid="entity-header"] [aria-label*="Available" i], [data-tid="entity-header"] [aria-label*="Disponible" i], [data-tid="entity-header"] [aria-label*="Online" i], [data-tid="entity-header"] [aria-label*="En línea" i], [data-tid="entity-header"] [aria-label*="Away" i], [data-tid="entity-header"] [aria-label*="Ausente" i], [data-tid="entity-header"] [aria-label*="Be right back" i], [data-tid="entity-header"] [aria-label*="Busy" i], [data-tid="entity-header"] [aria-label*="Ocupad" i], [data-tid="entity-header"] [aria-label*="Do not disturb" i], [data-tid="entity-header"] [aria-label*="No molestar" i], [data-tid="entity-header"] [aria-label*="In a call" i], [data-tid="entity-header"] [aria-label*="In a meeting" i], [data-tid="entity-header"] [aria-label*="Out of office" i], [data-tid="entity-header"] [aria-label*="Offline" i], [data-tid="entity-header"] [aria-label*="Desconectad" i], [data-tid="entity-header"] [aria-label*="Unknown" i]) [data-tid="message-pane-body"] .fui-ChatMessage:has(.fui-ChatMessage__avatar) .fui-ChatMessage__body {
    margin-top: 2px !important;
  }
}
.fui-FluentProvider .fui-ChatMessage__avatar {
  z-index: 2 !important;
  text-align: right !important;
  overflow: visible !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar > * {
  margin-left: auto !important;
  transform: translate(20px, -23px) !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar .fui-Avatar,
.fui-FluentProvider .fui-ChatMessage__avatar [class*="Avatar"] {
  width: 20px !important;
  height: 20px !important;
  min-width: 20px !important;
  font-size: 9px !important;
  line-height: 20px !important;
  letter-spacing: -0.04em !important;
}

/* Keep message bubbles, quoted replies and inner wrappers from trapping wheel scroll events */
.fui-FluentProvider .fui-ChatMessage,
.fui-FluentProvider .fui-ChatMessage__body,
.fui-FluentProvider .fui-ChatMessage__body > div,
.fui-FluentProvider .fui-ChatMyMessage__body,
.fui-FluentProvider .fui-ChatMyMessage__body > div,
.fui-FluentProvider [data-tid="chat-pane-message"],
.fui-FluentProvider [data-tid="message-body-content"],
.fui-FluentProvider [data-tid="message-body-content"] > div,
.fui-FluentProvider [data-tid="quoted-reply-root"],
.fui-FluentProvider [data-tid="quoted-reply-card"] {
  overflow: visible !important;
  overscroll-behavior: auto !important;
  overflow-wrap: anywhere !important;
}

/* Keep the floating hover reaction toolbar slightly more compact without overriding Floating UI's transform */
.fui-FluentProvider [data-tid="message-actions-toolbar"] {
  opacity: 0.92 !important;
  padding: 0 3px !important;
  gap: 1px !important;
}
.fui-FluentProvider [data-tid="message-actions-toolbar"]:hover {
  opacity: 1 !important;
}

/* Message authors, timestamps, date dividers, links, mentions & code */
.fui-FluentProvider [data-tid="message-author-name"],
.fui-FluentProvider .fui-ChatMessage__author,
.fui-FluentProvider .fui-ChatMessage__author * {
  color: #${bright_cyan} !important;
  font-size: 12px !important;
  font-weight: 600 !important;
}
.fui-FluentProvider [data-tid="message-pane-body"] time,
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="timestamp"],
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="edited"],
.fui-FluentProvider .fui-ChatMessage__timestamp,
.fui-FluentProvider .fui-ChatMyMessage__timestamp {
  color: #${normal_yellow} !important;
  font-size: 11px !important;
}
/* Hide redundant timestamps on fused continuation messages (avoids duplicate time & hover row-height jitter) */
.fui-FluentProvider [data-tid="message-pane-body"]:has(.fui-ChatMessage__avatar) .fui-ChatMessage:not(:has(.fui-ChatMessage__avatar)) .fui-ChatMessage__timestamp,
.fui-FluentProvider [data-tid="message-pane-body"]:has(.fui-ChatMessage__avatar) .fui-ChatMessage:not(:has(.fui-ChatMessage__avatar)) time {
  display: none !important;
}
.fui-FluentProvider [data-tid="message-divider"],
.fui-FluentProvider [data-tid="message-pane-body"] .fui-Divider {
  color: #${normal_yellow} !important;
  text-transform: uppercase !important;
  letter-spacing: 0.08em !important;
  font-size: 11px !important;
}
.fui-FluentProvider [data-tid="message-pane-body"] a,
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid*="translate"],
.fui-FluentProvider [data-tid="message-pane-body"] button[aria-label*="Translate" i],
.fui-FluentProvider .fui-Link {
  color: #${bright_blue} !important;
}
.fui-FluentProvider .fui-ChatMessage__body code,
.fui-FluentProvider .fui-ChatMessage__body pre,
.fui-FluentProvider .fui-ChatMyMessage__body code,
.fui-FluentProvider .fui-ChatMyMessage__body pre {
  background-color: ${c_bg_rail} !important;
  color: #${normal_green} !important;
  border: 1px solid ${c_stroke2} !important;
}
.fui-FluentProvider .fui-ChatMessage__body [itemtype*="Mention"],
.fui-FluentProvider .fui-ChatMessage__body [data-tid*="mention"] {
  color: #${bright_yellow} !important;
  background-color: color-mix(in srgb, #${bright_yellow} 16%, transparent) !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body [itemtype*="Mention"],
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="mention"] {
  color: ${c_on_magenta} !important;
  background-color: color-mix(in srgb, ${c_on_magenta} 16%, transparent) !important;
}

/* Own sent messages: pure theme magenta bubble (exact colors.toml purple, borderless, compact TUI block) */
.fui-FluentProvider .fui-ChatMyMessage__body {
  background-color: ${c_my_msg_bg} !important;
  border: none !important;
  color: ${c_on_magenta} !important;
  font-size: 12px !important;
  line-height: 1.4 !important;
  padding: 6px 10px !important;
  margin-top: 2px !important;
  margin-bottom: 0px !important;
  /* Teams paints own sent messages with a hardcoded purple gradient */
  background-image: none !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body,
.fui-FluentProvider .fui-ChatMyMessage__body *:not(code):not(pre) {
  color: ${c_on_magenta} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body a,
.fui-FluentProvider .fui-ChatMyMessage__body:hover a {
  color: ${c_on_magenta} !important;
  text-decoration: underline !important;
}

/* Hover state for own sent messages */
.fui-FluentProvider .fui-ChatMyMessage__body:hover {
  background-color: ${c_my_msg_bg_hover} !important;
  border-color: transparent !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body:hover,
.fui-FluentProvider .fui-ChatMyMessage__body:hover *:not(code):not(pre) {
  color: ${c_on_magenta} !important;
}

/* Inline message edit mode: use editor surface + readable foreground instead of sent-bubble contrast */
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea),
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea):hover {
  background-color: ${c_bg2} !important;
  border: 1px solid ${b_brand} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) *:not(svg):not(path),
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea):hover *:not(svg):not(path),
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid="ckeditor"],
.fui-FluentProvider [data-tid="message-pane-body"] [data-tid="ckeditor"] *:not(svg):not(path),
.fui-FluentProvider [data-tid="message-pane-body"] [contenteditable="true"],
.fui-FluentProvider [data-tid="message-pane-body"] [contenteditable="true"] *:not(svg):not(path) {
  color: ${c_fg1} !important;
  caret-color: ${b_brand} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea):hover button svg {
  color: ${c_fg2} !important;
  fill: ${c_fg2} !important;
}
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[aria-label*="Done" i] svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[aria-label*="Save" i] svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[aria-label*="Listo" i] svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[aria-label*="Guardar" i] svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[data-tid*="done" i] svg,
.fui-FluentProvider .fui-ChatMyMessage__body:has([contenteditable="true"], [data-tid="ckeditor"], textarea) button[data-tid*="send" i] svg {
  color: #${normal_green} !important;
  fill: #${normal_green} !important;
}

/* Keep standalone jumbo emojis, stickers & GIFs borderless/transparent (both received and sent) */
.fui-FluentProvider .fui-ChatMessage__body:has(img[src*="emoticons"][src*="/50_"], img[src*="emoticons"][src*="/80_"], img[src*="emoticons"][src*="/100_"], img[src*="emoticons"][src*="/120_"], img[src*="emoticons"][src*="/160_"], img[src*="stickers"], img[src*="giphy"], [class*="jumbo" i], [data-tid*="sticker" i], [data-tid*="giphy" i]),
.fui-FluentProvider .fui-ChatMessage__body:has(img[src*="emoticons"][src*="/50_"], img[src*="emoticons"][src*="/80_"], img[src*="emoticons"][src*="/100_"], img[src*="emoticons"][src*="/120_"], img[src*="emoticons"][src*="/160_"], img[src*="stickers"], img[src*="giphy"], [class*="jumbo" i], [data-tid*="sticker" i], [data-tid*="giphy" i]):hover,
.fui-FluentProvider .fui-ChatMyMessage__body:has(img[src*="emoticons"][src*="/50_"], img[src*="emoticons"][src*="/80_"], img[src*="emoticons"][src*="/100_"], img[src*="emoticons"][src*="/120_"], img[src*="emoticons"][src*="/160_"], img[src*="stickers"], img[src*="giphy"], [class*="jumbo" i], [data-tid*="sticker" i], [data-tid*="giphy" i]),
.fui-FluentProvider .fui-ChatMyMessage__body:has(img[src*="emoticons"][src*="/50_"], img[src*="emoticons"][src*="/80_"], img[src*="emoticons"][src*="/100_"], img[src*="emoticons"][src*="/120_"], img[src*="emoticons"][src*="/160_"], img[src*="stickers"], img[src*="giphy"], [class*="jumbo" i], [data-tid*="sticker" i], [data-tid*="giphy" i]):hover {
  background-color: transparent !important;
  border-color: transparent !important;
  border: none !important;
  padding: 0 !important;
  margin-left: 0 !important;
  min-height: 0 !important;
  width: auto !important;
  min-width: 0 !important;
  max-width: none !important;
}

/* Reply/quote cards: fill the entire quote wrapper uniformly (including behind the accent bar) */
.fui-FluentProvider blockquote:has([data-tid="quoted-reply-card"]),
.fui-FluentProvider [role="button"]:has([data-tid="quoted-reply-card"]),
.fui-FluentProvider [data-tid="quoted-reply-root"],
.fui-FluentProvider div:not(.fui-ChatMessage__body):not(.fui-ChatMyMessage__body):not([data-tid="chat-pane-message"]):not([data-tid="message-body-content"]):has(> [data-tid="quoted-reply-card"]),
.fui-FluentProvider [data-tid="quoted-reply-card"] {
  background-color: ${c_bg_rail} !important;
  border-color: ${c_stroke2} !important;
  border-radius: 0px !important;
}
.fui-FluentProvider [data-tid="quoted-reply-card"],
.fui-FluentProvider [data-tid="quoted-reply-card"] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid="quoted-reply-card"],
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid="quoted-reply-card"] *,
.fui-FluentProvider [data-tid="quoted-reply-card"] [data-tid="quoted-reply-timestamp"],
.fui-FluentProvider [data-tid="quoted-reply-card"] [data-tid="quoted-reply-preview-content"],
.fui-FluentProvider [data-tid="quoted-reply-card"] .fui-StyledText {
  color: ${c_fg1} !important;
}

/* File attachment cards inside messages (keep legible on both received and sent bubbles) */
.fui-FluentProvider [data-tid="file-chiclet"],
.fui-FluentProvider [data-tid*="file-card" i],
.fui-FluentProvider [data-tid*="attachment-card" i],
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid="file-chiclet"],
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="file-card" i],
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="attachment" i][role="group"],
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="attachment" i] [role="button"] {
  background-color: ${c_bg_rail} !important;
  border: 1px solid ${c_stroke2} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="file-chiclet"] *,
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid="file-chiclet"] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid="file-chiclet"] *,
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="file-card" i] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid*="file-card" i] *,
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid*="attachment" i] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid*="attachment" i] * {
  color: ${c_fg1} !important;
}

/* Reaction bar: full-bleed greyish-purple footer attached flush to the bottom of the message */
.fui-FluentProvider .fui-ChatMessage__reactions,
.fui-FluentProvider .fui-ChatMyMessage__reactions,
.fui-FluentProvider [data-tid="message-reactions"] {
  background-color: color-mix(in srgb, #${normal_magenta} 16%, ${c_bg2}) !important;
  display: flex !important;
  align-items: center !important;
  gap: 2px !important;
  width: calc(100% + 20px) !important;
  min-width: calc(100% + 20px) !important;
  height: auto !important;
  min-height: 24px !important;
  padding: 2px 6px !important;
  margin: 6px -10px -6px -10px !important;
  box-sizing: border-box !important;
  top: 0 !important;
  bottom: auto !important;
  transform: none !important;
}
.fui-FluentProvider .fui-ChatMessage__reactions {
  justify-content: flex-start !important;
}
.fui-FluentProvider .fui-ChatMyMessage__reactions {
  justify-content: flex-end !important;
}
.fui-FluentProvider .fui-ChatMessage__reactions > *,
.fui-FluentProvider .fui-ChatMyMessage__reactions > *,
.fui-FluentProvider [data-tid="message-reactions"] > * {
  gap: 2px !important;
  column-gap: 2px !important;
}
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"],
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-button"] {
  background-color: transparent !important;
  color: ${c_fg1} !important;
  border: none !important;
  box-shadow: none !important;
  margin: 0 !important;
  padding: 1px 4px !important;
  gap: 4px !important;
  min-width: auto !important;
  min-height: 20px !important;
  height: 20px !important;
  font-size: 11px !important;
}
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"]:hover,
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-button"]:hover {
  background-color: color-mix(in srgb, #${normal_magenta} 28%, ${c_bg2}) !important;
}
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"] .fui-StyledText,
.fui-FluentProvider [data-tid="diverse-reaction-pill-button"] *,
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid="diverse-reaction-pill-button"] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid="diverse-reaction-pill-button"] * {
  color: ${c_fg1} !important;
  font-size: 11px !important;
  font-weight: 600 !important;
}
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-icon"],
.fui-FluentProvider [data-tid="add-reaction-picker-entry-point-icon"] *,
.fui-FluentProvider .fui-ChatMyMessage__body [data-tid="add-reaction-picker-entry-point-icon"] *,
.fui-FluentProvider .fui-ChatMyMessage__body:hover [data-tid="add-reaction-picker-entry-point-icon"] * {
  fill: ${c_fg2} !important;
  color: ${c_fg2} !important;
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

/* Initials-only avatars + Instagram-story style presence rings (replaces overlapping status dot) */
.fui-FluentProvider .fui-Avatar {
  overflow: visible !important;
  border-radius: 50% !important;
}
.fui-FluentProvider .fui-Avatar,
.fui-FluentProvider .fui-Avatar *,
.fui-FluentProvider .fui-Avatar__image,
.fui-FluentProvider .fui-Avatar__icon,
.fui-FluentProvider .fui-Avatar__initials {
  mask-image: none !important;
  -webkit-mask-image: none !important;
  clip-path: none !important;
}
.fui-FluentProvider .fui-Avatar__image,
.fui-FluentProvider .fui-Avatar__icon,
.fui-FluentProvider .fui-Avatar__initials {
  border-radius: 50% !important;
}
.fui-FluentProvider .fui-Avatar__icon {
  background-color: ${b_brand} !important;
  color: ${b_on_brand} !important;
}
.fui-FluentProvider .fui-Avatar__initials {
  color: ${b_on_brand} !important;
  background-color: transparent !important;
}

/* Hide the corner presence badge dot + its dark cutout backing (keep in DOM for :has() matching) */
.fui-FluentProvider .fui-Avatar .fui-PresenceBadge,
.fui-FluentProvider .fui-Avatar .fui-Avatar__badge,
.fui-FluentProvider .fui-Avatar [class*="PresenceBadge"],
.fui-FluentProvider .fui-Avatar [class*="badge" i],
.fui-FluentProvider .fui-Avatar [data-tid*="presence" i],
.fui-FluentProvider .fui-ChatMessage__avatar .fui-PresenceBadge,
.fui-FluentProvider .fui-ChatMessage__avatar .fui-Avatar__badge,
.fui-FluentProvider .fui-ChatMessage__avatar [class*="PresenceBadge"],
.fui-FluentProvider .fui-ChatMessage__avatar [class*="badge" i],
.fui-FluentProvider .fui-ChatMessage__avatar [data-tid*="presence" i] {
  opacity: 0 !important;
  background-color: transparent !important;
  border-color: transparent !important;
  box-shadow: none !important;
  pointer-events: none !important;
}

/* Presence ring colors mapped from the active Omarchy theme */
/* Offline / Unknown (default muted ring) */
.fui-FluentProvider .fui-Avatar:has([aria-label*="Offline" i], [aria-label*="Desconectad" i], [aria-label*="Unknown" i], [aria-label*="Desconocid" i], [title*="Offline" i], [title*="Desconectad" i]),
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Offline" i], [aria-label*="Desconectad" i], [aria-label*="Unknown" i], [aria-label*="Desconocid" i]) .fui-Avatar {
  box-shadow: 0 0 0 1.5px ${c_bg_rail}, 0 0 0 3px ${c_stroke1} !important;
}
/* Available / Online (green ring) */
.fui-FluentProvider .fui-Avatar:has([aria-label*="Available" i], [aria-label*="Disponible" i], [aria-label*="Online" i], [aria-label*="En línea" i], [title*="Available" i], [title*="Disponible" i]),
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Available" i], [aria-label*="Disponible" i], [aria-label*="Online" i], [aria-label*="En línea" i]) .fui-Avatar {
  box-shadow: 0 0 0 1.5px ${c_bg_rail}, 0 0 0 3px #${normal_green} !important;
}
/* Away / Be right back (yellow ring) */
.fui-FluentProvider .fui-Avatar:has([aria-label*="Away" i], [aria-label*="Ausente" i], [aria-label*="Be right back" i], [aria-label*="Vuelvo enseguida" i], [title*="Away" i], [title*="Ausente" i]),
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Away" i], [aria-label*="Ausente" i], [aria-label*="Be right back" i], [aria-label*="Vuelvo enseguida" i]) .fui-Avatar {
  box-shadow: 0 0 0 1.5px ${c_bg_rail}, 0 0 0 3px #${normal_yellow} !important;
}
/* Busy / Do not disturb / In a call / Meeting / Presenting (red ring) */
.fui-FluentProvider .fui-Avatar:has([aria-label*="Busy" i], [aria-label*="Ocupad" i], [aria-label*="Do not disturb" i], [aria-label*="No molestar" i], [aria-label*="In a call" i], [aria-label*="En una llamada" i], [aria-label*="In a meeting" i], [aria-label*="En una reunión" i], [aria-label*="Presenting" i], [aria-label*="Presentando" i], [title*="Busy" i], [title*="Ocupad" i], [title*="Do not disturb" i], [title*="No molestar" i]),
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Busy" i], [aria-label*="Ocupad" i], [aria-label*="Do not disturb" i], [aria-label*="No molestar" i], [aria-label*="In a call" i], [aria-label*="In a meeting" i], [aria-label*="Presenting" i]) .fui-Avatar {
  box-shadow: 0 0 0 1.5px ${c_bg_rail}, 0 0 0 3px #${normal_red} !important;
}
/* Out of office (magenta ring) */
.fui-FluentProvider .fui-Avatar:has([aria-label*="Out of office" i], [aria-label*="Fuera de la oficina" i], [title*="Out of office" i], [title*="Fuera de la oficina" i]),
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Out of office" i], [aria-label*="Fuera de la oficina" i]) .fui-Avatar {
  box-shadow: 0 0 0 1.5px ${c_bg_rail}, 0 0 0 3px #${normal_magenta} !important;
}
/* Thinner gap ring on compact 20px chat message avatars so they blend seamlessly with the chat canvas */
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Offline" i], [aria-label*="Desconectad" i], [aria-label*="Unknown" i], [aria-label*="Desconocid" i]) .fui-Avatar {
  box-shadow: 0 0 0 1px ${c_bg1}, 0 0 0 2.5px ${c_stroke1} !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Available" i], [aria-label*="Disponible" i], [aria-label*="Online" i], [aria-label*="En línea" i]) .fui-Avatar {
  box-shadow: 0 0 0 1px ${c_bg1}, 0 0 0 2.5px #${normal_green} !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Away" i], [aria-label*="Ausente" i], [aria-label*="Be right back" i], [aria-label*="Vuelvo enseguida" i]) .fui-Avatar {
  box-shadow: 0 0 0 1px ${c_bg1}, 0 0 0 2.5px #${normal_yellow} !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Busy" i], [aria-label*="Ocupad" i], [aria-label*="Do not disturb" i], [aria-label*="No molestar" i], [aria-label*="In a call" i], [aria-label*="In a meeting" i], [aria-label*="Presenting" i]) .fui-Avatar {
  box-shadow: 0 0 0 1px ${c_bg1}, 0 0 0 2.5px #${normal_red} !important;
}
.fui-FluentProvider .fui-ChatMessage__avatar:has([aria-label*="Out of office" i], [aria-label*="Fuera de la oficina" i]) .fui-Avatar {
  box-shadow: 0 0 0 1px ${c_bg1}, 0 0 0 2.5px #${normal_magenta} !important;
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
  background-color: ${b_brand_surface} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider .fui-Button--primary:hover,
.fui-FluentProvider button[class*="primary"]:hover {
  background-color: ${b_brand_surface_hover} !important;
  color: ${c_fg1} !important;
}
.fui-FluentProvider [data-tid="compose"] button {
  color: ${c_fg2} !important;
}
.fui-FluentProvider [data-tid="compose"] button:hover {
  color: ${b_brand} !important;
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
  border-radius: 0px !important;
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
  "appearance": {
    "cssLocation": "${target_css}"
  }
}
JSONEOF
        return 0
    fi

    if command -v jq >/dev/null 2>&1; then
        local current_css
        current_css=$(jq -r '.appearance.cssLocation // .customCSSLocation // empty' "$config_file" 2>/dev/null || true)
        if [[ -z "$current_css" || "$current_css" == */omarchy.css || "$current_css" == */teams-for-linux.css ]]; then
            local tmp_file
            tmp_file=$(mktemp)
            if jq --arg css "$target_css" '
                del(.customCSSLocation)
                | .appearance = ((.appearance // {}) + {cssLocation: $css})
            ' "$config_file" > "$tmp_file" 2>/dev/null; then
                mv "$tmp_file" "$config_file"
            else
                rm -f "$tmp_file"
                warning "Could not parse $config_file; set appearance.cssLocation to $target_css manually."
            fi
        fi
    elif command -v python3 >/dev/null 2>&1; then
        python3 - "$config_file" "$target_css" << 'PYEOF' || warning "Could not update $config_file; set appearance.cssLocation to $target_css manually."
import json, sys

cfg_path, target_css = sys.argv[1], sys.argv[2]
with open(cfg_path, "r", encoding="utf-8") as f:
    data = json.load(f)

if not isinstance(data, dict):
    sys.exit(1)

appearance = data.get("appearance")
if not isinstance(appearance, dict):
    appearance = {}
current = appearance.get("cssLocation") or data.get("customCSSLocation") or ""
if not current or current.endswith("/omarchy.css") or current.endswith("/teams-for-linux.css"):
    data.pop("customCSSLocation", None)
    appearance["cssLocation"] = target_css
    data["appearance"] = appearance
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
