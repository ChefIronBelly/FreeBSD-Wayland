#!/bin/sh

count=0
weather="**"
osname=$(uname)-$(uname -r)

while true; do
    # Fetch weather on startup (count == 0) and every 60 minutes (3600 seconds)
    if [ "$count" -eq 0 ]; then
        new_weather=$(curl -s --max-time 5 "wttr.in/?format=%t+%C")
        # Only update if curl succeeded and didn't return an HTML error page
        case "$new_weather" in
            ""|*html*|*Unknown*) ;;
            *) weather=" | $new_weather" ;;
        esac
    fi

    printf "%s%s\n" "$osname $weather|"" $(date +'%a %b %d, %I:%M %p')" 

    count=$(( (count + 1) % 3600 ))
    sleep 1
done
