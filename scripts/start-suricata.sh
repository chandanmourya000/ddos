#!/usr/bin/env bash
# Start Suricata using the configured interface and show live alerts.

set -e

INTERFACE="ens33"  # change if your gateway interface has a different name

if [[ $EUID -ne 0 ]]; then
  echo "[!] Please run this script with sudo:" >&2
  echo "    sudo $0" >&2
  exit 1
fi

echo "[*] Starting Suricata on interface: $INTERFACE"
# Use systemd-managed Suricata with our /etc/suricata/suricata.yaml
systemctl restart suricata
sleep 2
systemctl status suricata --no-pager
echo "[+] Suricata started successfully"

#echo
#echo "[*] Tailing Suricata fast.log for alerts (Ctrl+C to stop):"
# tail -f /var/log/suricata/fast.log
