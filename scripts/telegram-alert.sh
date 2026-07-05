#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${HOME}/final-project-security/configs/telegram/telegram-alert.env"

if [[ ! -f "${CONFIG_FILE}" ]]; then
  echo "[!] Telegram config not found: ${CONFIG_FILE}"
  exit 1
fi

source "${CONFIG_FILE}"

MESSAGE="${1:-No message provided}"

mkdir -p "$(dirname "${ALERT_LOG}")"

log_local() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${MESSAGE}" >> "${ALERT_LOG}"
}

send_telegram() {
  curl -sS \
    -X POST "https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage" \
    -d "chat_id=${TELEGRAM_CHAT_ID}" \
    --data-urlencode "text=${MESSAGE}" \
    >/dev/null
}

log_local

if send_telegram; then
  echo "[+] Telegram alert sent."
else
  echo "[!] Telegram send failed. Alert saved locally."
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] Telegram send failed" >> "${ALERT_LOG}"
fi
