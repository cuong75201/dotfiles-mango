#!/bin/sh

# Keep the same client targeted even if changing its state moves focus.
client=$(mmsg get focusing-client) || exit 1
id=$(printf '%s\n' "$client" | jq -r '.id // empty')
[ -n "$id" ] || exit 0

floating=$(printf '%s\n' "$client" | jq -r '.is_floating')
overlay=$(printf '%s\n' "$client" | jq -r '.is_overlay')

# A fully floating overlay returns to tiling; any other state becomes both.
if [ "$floating" = true ] && [ "$overlay" = true ]; then
    mmsg dispatch toggleoverlay "client,$id" || exit 1
    state=$(mmsg get client "$id") || exit 1
    [ "$(printf '%s\n' "$state" | jq -r '.is_floating')" = true ] &&
        mmsg dispatch togglefloating "client,$id"
else
    if [ "$overlay" != true ]; then
        mmsg dispatch toggleoverlay "client,$id" || exit 1
    fi
    state=$(mmsg get client "$id") || exit 1
    [ "$(printf '%s\n' "$state" | jq -r '.is_floating')" = true ] ||
        mmsg dispatch togglefloating "client,$id"
fi
