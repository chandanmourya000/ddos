#!/usr/bin/env bash
# Copy project Suricata and Fail2Ban configs into /etc on this Ubuntu VM.
# This makes the running system use the configs from this repository.

set -e

if [[ $EUID -ne 0 ]]; then
  echo "[!] Please run this script with sudo:" >&2
  echo "    sudo $0" >&2
  exit 1
fi

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[*] Using project root: $PROJECT_ROOT"

echo "[*] Copying Suricata config and rules..."
mkdir -p /etc/suricata/rules
cp -f "$PROJECT_ROOT/suricata/suricata.yaml" /etc/suricata/suricata.yaml
cp -f "$PROJECT_ROOT/suricata/suricata.rules" /etc/suricata/rules/suricata.rules

echo "[*] Copying Fail2Ban config and filter..."
mkdir -p /etc/fail2ban/filter.d
cp -f "$PROJECT_ROOT/fail2ban/jail.local" /etc/fail2ban/jail.local
cp -f "$PROJECT_ROOT/fail2ban/suricata-ddos.conf" /etc/fail2ban/filter.d/suricata-ddos.conf

echo "[*] Copying Fail2Ban custom actions..."
mkdir -p /etc/fail2ban/action.d
cp -f "$PROJECT_ROOT/fail2ban/log-ban.conf" /etc/fail2ban/action.d/log-ban.conf

echo "[*] Restarting Suricata and Fail2Ban..."
systemctl restart suricata
systemctl restart fail2ban

echo "[+] Configs applied. Useful checks:"
echo "    sudo suricata -T -c /etc/suricata/suricata.yaml -v"
echo "    sudo fail2ban-client status suricata-ddos"
