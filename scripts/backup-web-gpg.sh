#!/usr/bin/env bash
set -euo pipefail

CONFIG_FILE="${HOME}/final-project-security/configs/backup/backup-web.env"

if [[ ! -f "${CONFIG_FILE}" ]]; then
  echo "[!] Config file not found: ${CONFIG_FILE}"
  exit 1
fi

source "${CONFIG_FILE}"

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
HOSTNAME_VALUE="$(hostname)"
ARCHIVE_NAME="web-${HOSTNAME_VALUE}-${TIMESTAMP}.tar.gz"
ARCHIVE_PATH="/tmp/${ARCHIVE_NAME}"
ENCRYPTED_PATH="${BACKUP_DEST}/${ARCHIVE_NAME}.gpg"

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | sudo tee -a "${BACKUP_LOG}" >/dev/null
}

echo "[+] Starting encrypted backup..."
sudo mkdir -p "${BACKUP_DEST}"
sudo chmod 700 "${BACKUP_DEST}"

log "Starting backup from ${BACKUP_SOURCE}"

echo "[+] Creating archive..."
sudo tar -czf "${ARCHIVE_PATH}" -C "$(dirname "${BACKUP_SOURCE}")" "$(basename "${BACKUP_SOURCE}")"

log "Archive created at ${ARCHIVE_PATH}"

echo "[+] Encrypting archive with GnuPG..."
sudo gpg --batch --yes \
  --pinentry-mode loopback \
  --passphrase-file "<REDACTED_PASSPHRASE>" \
  --symmetric \
  --cipher-algo "${GPG_CIPHER}" \
  --output "${ENCRYPTED_PATH}" \
  "${ARCHIVE_PATH}"

echo "[+] Removing temporary unencrypted archive..."
sudo shred -u "${ARCHIVE_PATH}"

sudo chmod 600 "${ENCRYPTED_PATH}"

log "Encrypted backup created at ${ENCRYPTED_PATH}"
log "Backup finished successfully"

echo "[+] Backup completed: ${ENCRYPTED_PATH}"
