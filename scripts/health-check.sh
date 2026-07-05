#!/usr/bin/env bash
set -euo pipefail

echo "=============================="
echo " Final Project Health Check"
echo "=============================="

echo
echo "[1] System"
hostnamectl | grep -E 'Operating System|Kernel|Hostname' || true

echo
echo "[2] Active User"
whoami
id

echo
echo "[3] Listening Ports"
sudo ss -tulpen | grep -E ':(22|80|3306|53)' || true

echo
echo "[4] SSH Effective Config"
sudo sshd -T | grep -E 'permitrootlogin|passwordauthentication|maxauthtries|logingracetime|x11forwarding'

echo
echo "[5] Firewall Policy"
sudo iptables -L -n -v | head -n 40

echo
echo "[6] Apache"
systemctl is-active apache2

echo
echo "[7] MariaDB"
systemctl is-active mariadb

echo
echo "[8] Cron"
systemctl is-active cron

echo
echo "[9] Portscan Monitor"
systemctl is-active portscan-monitor || true

echo
echo "[10] Backup Files"
sudo ls -lah /backup/web || true

echo
echo "[11] Alert Log"
tail -n 5 ~/final-project-security/logs/portscan-alert.log || true

echo
echo "Health check completed."
