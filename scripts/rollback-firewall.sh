#!/usr/bin/env bash
set -euo pipefail

echo "[+] Rolling back firewall to permissive lab mode..."

sudo iptables -F
sudo iptables -X

sudo iptables -P INPUT ACCEPT
sudo iptables -P FORWARD ACCEPT
sudo iptables -P OUTPUT ACCEPT

sudo netfilter-persistent save

echo "[+] Firewall rollback completed. INPUT/FORWARD/OUTPUT set to ACCEPT."
