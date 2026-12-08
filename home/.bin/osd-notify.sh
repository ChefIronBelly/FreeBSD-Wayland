#!/bin/sh
set -eu

case "${1:-}" in
    vol-up)
        mixer vol.volume=+0.05 >/dev/null
        ;;
    vol-down)
        mixer vol.volume=-0.05 >/dev/null
        ;;
    vol-mute)
        mixer vol.mute=toggle >/dev/null
        ;;
    bright-up)
        backlight +5 >/dev/null
        ;;
    bright-down)
        backlight -5 >/dev/null
        ;;
    *)
        exit 1
        ;;
esac

case "$1" in
vol-*)
        muted=$(mixer -o vol.mute 2>/dev/null | sed 's/.*=//' || true)
        vol_raw=$(mixer -o vol.volume 2>/dev/null | sed 's/.*=//' || echo "0")
        pct=$(awk -v v="$vol_raw" '
            BEGIN {
                n = split(v, ch, ":")
                sum = 0
                cnt = 0
                for (i = 1; i <= n; i++) {
                    if (ch[i] ~ /^[0-9]+(\.[0-9]+)?$/) {
                        sum += ch[i] + 0
                        cnt++
                    }
                }
                if (cnt > 0) {
                    printf "%d", ((sum / cnt) * 100) + 0.5
                } else {
                    print 0
                }
            }
        ')
        if [ "$muted" = "on" ]; then
            notify-send -h string:x-canonical-private-synchronous:osd-vol -t 1500 "Volume: Muted (${pct}%)"
        else
            notify-send -h string:x-canonical-private-synchronous:osd-vol -t 1500 "Volume: ${pct}%"
        fi
        ;;
esac
