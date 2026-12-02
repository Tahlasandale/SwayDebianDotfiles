#!/bin/sh
# telegram-toggle.sh — Active / Désactive mobile-agy proprement avec verrou anti-rebond

LOCKFILE="/run/user/$(id -u)/telegram-toggle.lock"
ENV_FILE="$HOME/.config/mobile-agy/.env"

# Mutex : évite les clics concurrents
exec 9>"$LOCKFILE"
flock -n 9 || exit 0

get_env_val() {
    key="$1"
    [ -f "$ENV_FILE" ] || return 0
    grep -E "^[[:space:]]*${key}=" "$ENV_FILE" 2>/dev/null \
        | tail -n 1 \
        | sed -E "s/^[[:space:]]*${key}=[[:space:]]*//; s/^[\"']//; s/[\"'][[:space:]]*$//; s/[[:space:]]+$//"
}

state=$(systemctl --user is-active mobile-agy.service 2>/dev/null || true)

if [ "$state" = "active" ] || [ "$state" = "activating" ]; then
    systemctl --user stop mobile-agy.service 2>/dev/null || true

    count=0
    while [ "$count" -lt 40 ] && systemctl --user is-active --quiet mobile-agy.service 2>/dev/null; do
        sleep 0.05
        count=$((count + 1))
    done
else
    token=$(get_env_val "TELEGRAM_BOT_TOKEN")
    allowed=$(get_env_val "ALLOWED_USER_IDS")

    if [ -z "$token" ] || [ -z "$allowed" ]; then
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u normal "Antigravity Telegram" "Configure TELEGRAM_BOT_TOKEN et ALLOWED_USER_IDS dans ~/.config/mobile-agy/.env"
        fi
    else
        systemctl --user start mobile-agy.service 2>/dev/null || true

        count=0
        while [ "$count" -lt 40 ] && ! systemctl --user is-active --quiet mobile-agy.service 2>/dev/null; do
            sleep 0.05
            count=$((count + 1))
        done
    fi
fi

# Rafraîchissement garanti et instantané du module Waybar
pkill -RTMIN+10 waybar 2>/dev/null || true
