#!/bin/sh
# opencode-toggle.sh — Active / Désactive opencode-telegram proprement avec verrou anti-rebond

LOCKFILE="/run/user/$(id -u)/opencode-toggle.lock"
ENV_FILE="$HOME/.config/opencode-telegram-bot/.env"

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

state=$(systemctl --user is-active opencode-telegram.service 2>/dev/null || true)

if [ "$state" = "active" ] || [ "$state" = "activating" ]; then
    systemctl --user stop opencode-telegram.service 2>/dev/null || true

    count=0
    while [ "$count" -lt 40 ] && systemctl --user is-active --quiet opencode-telegram.service 2>/dev/null; do
        sleep 0.05
        count=$((count + 1))
    done
else
    token=$(get_env_val "TELEGRAM_BOT_TOKEN")
    allowed=$(get_env_val "TELEGRAM_ALLOWED_USER_ID")

    if [ -z "$token" ] || [ -z "$allowed" ]; then
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -u normal "OpenCode Telegram" "Configure TELEGRAM_BOT_TOKEN et TELEGRAM_ALLOWED_USER_ID dans ~/.config/opencode-telegram-bot/.env"
        fi
    else
        systemctl --user start opencode-telegram.service 2>/dev/null || true

        count=0
        while [ "$count" -lt 40 ] && ! systemctl --user is-active --quiet opencode-telegram.service 2>/dev/null; do
            sleep 0.05
            count=$((count + 1))
        done
    fi
fi

# Rafraîchissement garanti et instantané du module Waybar
pkill -RTMIN+11 waybar 2>/dev/null || true
