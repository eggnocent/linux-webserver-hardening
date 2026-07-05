#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${HOME}/final-project-security"
EVIDENCE_DIR="${PROJECT_DIR}/evidence"
SSH_DROPIN_DIR="/etc/ssh/sshd_config.d"
SSH_HARDENING_FILE="${SSH_DROPIN_DIR}/99-final-project-hardening.conf"

echo "[+] Starting SSH hardening..."
mkdir -p "${EVIDENCE_DIR}"

echo "[+] Backing up main SSH config..."
sudo cp /etc/ssh/sshd_config "${EVIDENCE_DIR}/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"

echo "[+] Creating SSH drop-in directory..."
sudo mkdir -p "${SSH_DROPIN_DIR}"

echo "[+] Writing SSH hardening config..."
sudo tee "${SSH_HARDENING_FILE}" >/dev/null <<'EOF'
# Final Project Keamanan Data - SSH Hardening
# Purpose:
# - Disable direct root login
# - Keep password login enabled for lab access
# - Reduce brute-force attempt window
# - Disable X11 forwarding

PermitRootLogin no
PasswordAuthentication yes
PubkeyAuthentication yes
MaxAuthTries 3
LoginGraceTime 30
X11Forwarding no
EOF

echo "[+] Validating SSH configuration..."
sudo sshd -t

echo "[+] Reloading SSH service..."
sudo systemctl reload ssh

echo "[+] Saving effective SSH configuration evidence..."
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|logingracetime|x11forwarding' \
  | tee "${EVIDENCE_DIR}/22-ssh-effective-config.txt"

echo "[+] SSH hardening completed successfully."
