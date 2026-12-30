#!/bin/sh

state_file="$HOME/.config/quickshell/mybar/.last-wallpaper"

if [ ! -r "$state_file" ]; then
    exit 0
fi

IFS= read -r wallpaper_path < "$state_file"

if [ ! -f "$wallpaper_path" ]; then
    exit 0
fi

attempt=0
while ! awww query >/dev/null 2>&1; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 50 ]; then
        exit 1
    fi
    sleep 0.1
done

awww img "$wallpaper_path" \
    --transition-type simple \
    --transition-duration 0

matugen image "$wallpaper_path" \
    --source-color-index 0 \
    --type scheme-tonal-spot \
    --contrast -0.5 \
    --quiet
