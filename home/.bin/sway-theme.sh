#!/usr/bin/env bash
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
WALLPAPER_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/wallpapers"
SWAY_THEME="$CONFIG_DIR/sway/theme.conf"
FOOT_THEME="$CONFIG_DIR/foot/theme.ini"
STATE_FILE="$CONFIG_DIR/sway/.current_theme"

mkdir -p "$CONFIG_DIR/sway" "$CONFIG_DIR/foot" "$WALLPAPER_DIR"

THEMES=("nord" "tokyonight" "gruvbox")

# Helper to write Sway + Foot theme files from palette variables
write_theme() {
    local name="$1" wallpaper="$2"
    local bg="$3" bg_alt="$4" bg_sel="$5" border_dim="$6"
    local fg="$7" fg_bright="$8"
    local accent="$9" accent_alt="${10}" urgent="${11}" warn="${12}"
    local sel_bg="${13}" sel_fg="${14}"
    local c0="${15}" c1="${16}" c2="${17}" c3="${18}"
    local c4="${19}" c5="${20}" c6="${21}" c7="${22}"
    local b0="${23}" b1="${24}" b2="${25}" b3="${26}"
    local b4="${27}" b5="${28}" b6="${29}" b7="${30}"

    # Use image wallpaper if found, otherwise fall back to theme's solid background color
    local bg_directive="output * bg #$bg solid_color"
    if [[ -n "$wallpaper" && -f "$wallpaper" ]]; then
        bg_directive="output * bg \"$wallpaper\" fill"
    fi

    cat > "$SWAY_THEME" << EOF
# Active Theme: $name
$bg_directive

# Borders & Gaps
default_border pixel 2
default_floating_border pixel 2
gaps inner 8
gaps outer 4
smart_gaps on
smart_borders on

# Window Borders (border, background, text, indicator, child_border)
client.focused          #$accent #$bg_alt #$fg_bright #$accent_alt #$accent
client.focused_inactive #$border_dim #$bg #$fg #$border_dim #$border_dim
client.unfocused        #$bg_alt #$bg #$fg #$bg_alt #$bg_alt
client.urgent           #$urgent #$urgent #$fg_bright #$urgent #$urgent
client.placeholder      #$bg #$bg #$fg #$bg #$bg
client.background       #$bg

# Unified swaybar (remove any bar { ... } block from ~/.config/sway/config)
bar {
    position top
    pango_markup enabled
    status_command ~/.bin/sway-status.sh

    colors {
        background         #$bg
        statusline         #$fg
        separator          #$border_dim

        focused_workspace  #$c5 #$c5 #$bg
        active_workspace   #$border_dim #$bg_alt #$fg_bright
        inactive_workspace #$border_dim #$bg_alt #$fg_bright
        urgent_workspace   #$urgent #$urgent #$fg_bright
        binding_mode       #$warn #$warn #$bg
    }
}
EOF

    cat > "$FOOT_THEME" << EOF
# Active Theme: $name
[colors-dark]
foreground=$fg
background=$bg

regular0=$c0
regular1=$c1
regular2=$c2
regular3=$c3
regular4=$c4
regular5=$c5
regular6=$c6
regular7=$c7

bright0=$b0
bright1=$b1
bright2=$b2
bright3=$b3
bright4=$b4
bright5=$b5
bright6=$b6
bright7=$b7

selection-foreground=$sel_fg
selection-background=$sel_bg
EOF

    echo "$name" > "$STATE_FILE"

    if pgrep -x sway >/dev/null; then
        swaymsg reload >/dev/null
    fi

    if command -v notify-send >/dev/null 2>&1; then
        notify-send "Sway Theme" "Switched to $name" >/dev/null 2>&1 || true
    fi
}

# Helper to find the first matching image extension (.jpg, .jpeg, .png, .webp)
find_wallpaper() {
    local base="$1"
    for ext in jpg jpeg png webp; do
        if [[ -f "$WALLPAPER_DIR/$base.$ext" ]]; then
            echo "$WALLPAPER_DIR/$base.$ext"
            return
        fi
    done
    echo ""
}

apply_palette() {
    local wp
    wp=$(find_wallpaper "$1")

    case "$1" in
        nord)
            write_theme "nord" "$wp" \
                "2e3440" "3b4252" "5e81ac" "4c566a" \
                "d8dee9" "eceff4" \
                "88c0d0" "8fbcbb" "bf616a" "ebcb8b" \
                "434c5e" "eceff4" \
                "3b4252" "bf616a" "a3be8c" "ebcb8b" "81a1c1" "b48ead" "88c0d0" "e5e9f0" \
                "4c566a" "bf616a" "a3be8c" "ebcb8b" "81a1c1" "b48ead" "8fbcbb" "eceff4"
            ;;
        tokyonight)
            write_theme "tokyonight" "$wp" \
                "1a1b26" "24283b" "3d59a1" "414868" \
                "c0caf5" "ffffff" \
                "7aa2f7" "7dcfff" "f7768e" "e0af68" \
                "283457" "c0caf5" \
                "15161e" "f7768e" "9ece6a" "e0af68" "7aa2f7" "bb9af7" "7dcfff" "a9b1d6" \
                "414868" "f7768e" "9ece6a" "e0af68" "7aa2f7" "bb9af7" "7dcfff" "c0caf5"
            ;;
        gruvbox)
            write_theme "gruvbox" "$wp" \
                "282828" "3c3836" "458588" "665c54" \
                "ebdbb2" "fbf1c7" \
                "83a598" "8ec07c" "cc241d" "d79921" \
                "504945" "ebdbb2" \
                "282828" "cc241d" "98971a" "d79921" "458588" "b16286" "689d6a" "a89984" \
                "928374" "fb4934" "b8bb26" "fabd2f" "83a598" "d3869b" "8ec07c" "ebdbb2"
            ;;
        *)
            echo "Unknown theme: $1 (available: ${THEMES[*]})" >&2
            exit 1
            ;;
    esac
}

MODE="${1:-next}"

if [[ "$MODE" == "next" ]]; then
    CURRENT=""
    [[ -f "$STATE_FILE" ]] && CURRENT=$(<"$STATE_FILE")
    NEXT="${THEMES[0]}"
    for i in "${!THEMES[@]}"; do
        if [[ "${THEMES[$i]}" == "$CURRENT" ]]; then
            NEXT_IDX=$(( (i + 1) % ${#THEMES[@]} ))
            NEXT="${THEMES[$NEXT_IDX]}"
            break
        fi
    done
    apply_palette "$NEXT"
elif [[ "$MODE" == "menu" ]]; then
    if command -v wofi >/dev/null 2>&1; then
        CHOICE=$(printf "%s\n" "${THEMES[@]}" | wofi --dmenu --prompt "Theme")
    elif command -v fuzzel >/dev/null 2>&1; then
        CHOICE=$(printf "%s\n" "${THEMES[@]}" | fuzzel --dmenu --prompt "Theme: ")
    elif command -v bemenu >/dev/null 2>&1; then
        CHOICE=$(printf "%s\n" "${THEMES[@]}" | bemenu -p "Theme")
    else
        echo "No supported dmenu launcher found" >&2
        exit 1
    fi
    [[ -n "${CHOICE:-}" ]] && apply_palette "$CHOICE"
else
    apply_palette "$MODE"
fi
