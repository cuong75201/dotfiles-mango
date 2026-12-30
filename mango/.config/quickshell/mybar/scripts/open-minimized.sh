#!/bin/sh

# focusid shows a specific scratchpad window, unlike restore_minimized,
# which otherwise picks the first minimized client in Mango's list.
[ "$#" -eq 2 ] || exit 2
id=$1
mode=$2
case $id in *[!0-9]*|'') exit 2 ;; esac
case $mode in float|restore|close) ;; *) exit 2 ;; esac

client=$(mmsg get client "$id") || exit 1
[ "$(printf '%s\n' "$client" | jq -r '.is_minimized')" = true ] || exit 0

if [ "$mode" = close ]; then
    # Request a normal close, never SIGKILL; do not close a window that was
    # restored after the list was opened.
    mmsg dispatch killclient "client,$id"
    exit $?
fi

mmsg dispatch focusid "client,$id" || exit 1

if [ "$mode" = restore ]; then
    # The selected window is now the shown, focused scratchpad. Mango's
    # restore_minimized will restore that window using its original float state.
    client=$(mmsg get client "$id") || exit 1
    [ "$(printf '%s\n' "$client" | jq -r '.is_focused')" = true ] || exit 1
    mmsg dispatch restore_minimized
fi
