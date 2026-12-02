#!/bin/sh
# waybar-telegram.sh — Module de statut JSON pour Waybar (mobile-agy)

ENV_FILE="$HOME/.config/mobile-agy/.env"

get_env_val() {
    key="$1"
    [ -f "$ENV_FILE" ] || return 0
    grep -E "^[[:space:]]*${key}=" "$ENV_FILE" 2>/dev/null \
        | tail -n 1 \
        | sed -E "s/^[[:space:]]*${key}=[[:space:]]*//; s/^[\"']//; s/[\"'][[:space:]]*$//; s/[[:space:]]+$//"
}

state=$(systemctl --user is-active mobile-agy.service 2>/dev/null || true)

case "$state" in
    active)
        printf '{"text":" ","alt":"running","tooltip":"Antigravity Telegram (En cours)\\n• Clic gauche : Éteindre\\n• Clic droit : Voir les logs","class":"running"}\n'
        ;;
    activating)
        printf '{"text":" ","alt":"starting","tooltip":"Antigravity Telegram (Démarrage en cours...)","class":"starting"}\n'
        ;;
    deactivating)
        printf '{"text":" ","alt":"stopping","tooltip":"Antigravity Telegram (Arrêt en cours...)","class":"stopping"}\n'
        ;;
    failed)
        printf '{"text":" ","alt":"failed","tooltip":"Antigravity Telegram (Erreur)\\n• Clic gauche : Redémarrer\\n• Clic droit : Voir les logs","class":"failed"}\n'
        ;;
    *)
        token=$(get_env_val "TELEGRAM_BOT_TOKEN")
        allowed=$(get_env_val "ALLOWED_USER_IDS")
        if [ -z "$token" ] || [ -z "$allowed" ]; then
            printf '{"text":" ","alt":"stopped","tooltip":"Antigravity Telegram (Non configuré)\\n• Renseigner ~/.config/mobile-agy/.env\\n• Clic droit : Voir les logs","class":"stopped"}\n'
        else
            printf '{"text":" ","alt":"stopped","tooltip":"Antigravity Telegram (Arrêté)\\n• Clic gauche : Allumer\\n• Clic droit : Voir les logs","class":"stopped"}\n'
        fi
        ;;
esac
