#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${HOME}/final-project-security"
TELEGRAM_SCRIPT="${PROJECT_DIR}/scripts/telegram-alert.sh"
ALERT_LOG="${PROJECT_DIR}/logs/portscan-alert.log"

INTERFACE="${1:-lo}"
THRESHOLD="${THRESHOLD:-5}"
WINDOW_SECONDS="${WINDOW_SECONDS:-15}"
STATE_DIR="/tmp/portscan-monitor"

mkdir -p "${STATE_DIR}"
mkdir -p "$(dirname "${ALERT_LOG}")"
touch "${ALERT_LOG}"

echo "[+] Starting portscan monitor on interface: ${INTERFACE}"
echo "[+] Threshold: ${THRESHOLD} TCP SYN packets within ${WINDOW_SECONDS} seconds"

sudo tcpdump -l -n -tt -i "${INTERFACE}" 'tcp[tcpflags] & tcp-syn != 0' 2>/dev/null | while read -r line; do
  SRC_IP="$(echo "${line}" | sed -nE 's/.* IP ([0-9]+\.[0-9]+\.[0-9]+\.[0-9]+)\.[0-9]+ > .*/\1/p')"
  DST_PORT="$(echo "${line}" | sed -nE 's/.* > [0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\.([0-9]+):.*/\1/p')"

  if [[ -z "${SRC_IP}" ]]; then
    continue
  fi

  NOW="$(date +%s)"
  SAFE_SRC="$(echo "${SRC_IP}" | tr '.' '_')"
  SRC_FILE="${STATE_DIR}/${SAFE_SRC}.log"

  echo "${NOW} ${DST_PORT:-unknown}" >> "${SRC_FILE}"

  awk -v now="${NOW}" -v window="${WINDOW_SECONDS}" '$1 >= now - window' "${SRC_FILE}" > "${SRC_FILE}.tmp"
  mv "${SRC_FILE}.tmp" "${SRC_FILE}"

  COUNT="$(wc -l < "${SRC_FILE}")"
  UNIQUE_PORTS="$(awk '{print $2}' "${SRC_FILE}" | sort -u | wc -l)"

  if [[ "${COUNT}" -ge "${THRESHOLD}" || "${UNIQUE_PORTS}" -ge "${THRESHOLD}" ]]; then
    MESSAGE="PORT SCAN ALERT
Time: $(date '+%Y-%m-%d %H:%M:%S')
Hostname: $(hostname)
Interface: ${INTERFACE}
Source IP: ${SRC_IP}
TCP SYN Count: ${COUNT}
Unique Destination Ports: ${UNIQUE_PORTS}
Window: ${WINDOW_SECONDS} seconds
Action: Logged and Telegram alert triggered"

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ${MESSAGE}" >> "${ALERT_LOG}"

    if [[ -x "${TELEGRAM_SCRIPT}" ]]; then
      "${TELEGRAM_SCRIPT}" "${MESSAGE}"
    else
      echo "[!] Telegram script not executable: ${TELEGRAM_SCRIPT}" >> "${ALERT_LOG}"
    fi

    : > "${SRC_FILE}"
  fi
done
