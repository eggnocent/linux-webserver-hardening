#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="${HOME}/final-project-security"
EVIDENCE_DIR="${PROJECT_DIR}/evidence"

mkdir -p "${EVIDENCE_DIR}"

echo "[+] Backing up current iptables rules..."
sudo iptables-save | tee "${EVIDENCE_DIR}/iptables-backup-before-apply-$(date +%Y%m%d-%H%M%S).rules" >/dev/null

echo "[+] Flushing old rules..."
sudo iptables -F
sudo iptables -X

echo "[+] Setting default policies..."
sudo iptables -P INPUT DROP
sudo iptables -P FORWARD DROP
sudo iptables -P OUTPUT ACCEPT

echo "[+] Allow loopback traffic..."
sudo iptables -A INPUT -i lo -j ACCEPT

echo "[+] Allow established and related traffic..."
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

echo "[+] Drop invalid packets..."
sudo iptables -A INPUT -m conntrack --ctstate INVALID -j DROP

echo "[+] Anti-spoofing basic rules..."
sudo iptables -A INPUT -s 127.0.0.0/8 ! -i lo -j DROP
sudo iptables -A INPUT -s 0.0.0.0/8 -j DROP
sudo iptables -A INPUT -s 224.0.0.0/4 -j DROP
sudo iptables -A INPUT -s 240.0.0.0/5 -j DROP

echo "[+] Allow limited ICMP for troubleshooting..."
sudo iptables -A INPUT -p icmp -m limit --limit 5/second --limit-burst 10 -j ACCEPT

echo "[+] Creating SYN flood protection chain..."
sudo iptables -N SYN_FLOOD
sudo iptables -A INPUT -p tcp --syn -j SYN_FLOOD
sudo iptables -A SYN_FLOOD -m limit --limit 20/second --limit-burst 40 -j RETURN
sudo iptables -A SYN_FLOOD -j DROP

echo "[+] Allow SSH with rate limiting..."
sudo iptables -A INPUT -p tcp --dport 22 -m conntrack --ctstate NEW -m limit --limit 6/minute --limit-burst 10 -j ACCEPT

echo "[+] Allow HTTP web service with rate limiting..."
sudo iptables -A INPUT -p tcp --dport 80 -m conntrack --ctstate NEW -m limit --limit 60/second --limit-burst 120 -j ACCEPT

echo "[+] Log dropped packets with rate limit..."
sudo iptables -A INPUT -m limit --limit 5/minute --limit-burst 10 -j LOG --log-prefix "FINALPROJECT-DROP: " --log-level 4

echo "[+] Final drop rule..."
sudo iptables -A INPUT -j DROP

echo "[+] Saving iptables evidence..."
sudo iptables -L -n -v --line-numbers | tee "${EVIDENCE_DIR}/34-iptables-after.txt"
sudo iptables-save | tee "${EVIDENCE_DIR}/35-iptables-after.rules"

echo "[+] Saving persistent rules..."
sudo netfilter-persistent save

echo "[+] Firewall applied successfully."
echo "[!] Test SSH and HTTP now before closing this session."
