#!/bin/sh
# waybar-reload.sh — Redémarre proprement Waybar (évite le bug multi-écrans de SIGUSR2 sur Waybar 0.12)

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
if [ -z "${WAYLAND_DISPLAY:-}" ]; then
    WAYLAND_DISPLAY=$(ls -1 "$XDG_RUNTIME_DIR"/wayland-* 2>/dev/null | grep -v '\.lock$' | head -n 1 | xargs -r basename)
    export WAYLAND_DISPLAY
fi
if [ -z "${SWAYSOCK:-}" ]; then
    SWAYSOCK=$(ls -1 "$XDG_RUNTIME_DIR"/sway-ipc.*.sock 2>/dev/null | head -n 1)
    export SWAYSOCK
fi

pkill -x waybar 2>/dev/null || true
count=0
while [ "$count" -lt 40 ] && pgrep -x waybar >/dev/null 2>&1; do
    sleep 0.05
    count=$((count + 1))
done

setsid waybar >"$XDG_RUNTIME_DIR/waybar.log" 2>&1 < /dev/null &
