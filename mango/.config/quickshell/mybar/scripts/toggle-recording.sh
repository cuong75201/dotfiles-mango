#!/bin/sh

runtime_dir="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
pid_file="$runtime_dir/mybar-wf-recorder.pid"
recording_dir="$HOME/Videos/Recordings"

if [ -r "$pid_file" ]; then
    IFS= read -r recorder_pid < "$pid_file"

    if [ -n "$recorder_pid" ] \
        && [ -r "/proc/$recorder_pid/comm" ] \
        && [ "$(sed -n '1p' "/proc/$recorder_pid/comm")" = "wf-recorder" ]; then
        kill -INT "$recorder_pid"
        : > "$pid_file"
        notify-send "Screen recorder" "Đã dừng và lưu video"
        exit 0
    fi
fi

if ! command -v wf-recorder >/dev/null 2>&1; then
    notify-send "Screen recorder" "Chưa cài wf-recorder"
    exit 1
fi

mkdir -p "$recording_dir"
output="$recording_dir/recording-$(date +%Y%m%d-%H%M%S).mp4"

wf-recorder -a -f "$output" >/dev/null 2>&1 &
recorder_pid=$!
printf '%s\n' "$recorder_pid" > "$pid_file"

notify-send "Screen recorder" "Đang quay màn hình và âm thanh"
