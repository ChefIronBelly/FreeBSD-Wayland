#!/bin/sh

count=0
weather="**"
osname=$(uname)-$(uname -r)

escape_pango() {
    printf '%s' "$1" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g'
}

while true; do
    if [ "$count" -eq 0 ]; then
        new_weather=$(curl -s --max-time 5 "wttr.in/?format=%t+%C")
        case "$new_weather" in
            ""|*html*|*Unknown*) ;;
            *) weather="$new_weather" ;;
        esac
    fi

    now=$(date +'%a %b %d, %I:%M %p')
    safe_os=$(escape_pango "$osname")
    safe_weather=$(escape_pango "$weather")
    safe_now=$(escape_pango "$now")
    sep='<span foreground="#6c7086">|</span>'

    printf '<span foreground="#81a1c1"><b>%s</b></span> %s <span foreground="#81a1c1"><b>%s</b></span> %s <span foreground="#81a1c1"><b>%s</b></span>\n' \
        "$safe_os" "$sep" "$safe_weather" "$sep" "$safe_now"

    count=$(( (count + 1) % 3600 ))
    sleep 1
done
