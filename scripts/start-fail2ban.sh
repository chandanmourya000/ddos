#!/usr/bin/env bash
# Start Fail2Ban and show status for the Suricata DDoS jail.

set -e

if [[ $EUID -ne 0 ]]; then
  echo "[!] Please run this script with sudo:" >&2
  echo "    sudo $0" >&2
  exit 1
fi

echo "[*] Restarting Fail2Ban..."
systemctl restart fail2ban
sleep 2

echo
echo "[*] Overall Fail2Ban status:"
fail2ban-client status || true

echo
echo "[*] Status of suricata-ddos jail:"
fail2ban-client status suricata-ddos || true
