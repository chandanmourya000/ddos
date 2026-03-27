#!/usr/bin/env bash
# Install core packages for the DDoS protection lab on Ubuntu.
# Safe to run multiple times; uses apt to install:
#   - Suricata (IDS)
#   - Fail2Ban (bans IPs based on Suricata alerts)
#   - Netdata (monitoring dashboard)
#   - hping3 (attack simulation from this VM, if desired)

set -e

if [[ $EUID -ne 0 ]]; then
  echo "[!] Please run this script with sudo:" >&2
  echo "    sudo $0" >&2
  exit 1
fi

echo "[*] Updating package index..."
apt update -y

echo "[*] Installing Suricata, Fail2Ban, Netdata, hping3..."
apt install -y suricata fail2ban netdata hping3

echo "[*] Enabling and starting services (Suricata, Fail2Ban, Netdata)..."
systemctl enable suricata fail2ban netdata
systemctl restart suricata fail2ban netdata || true

echo "[+] Installation complete. Next steps:"
echo "    1) Edit suricata/suricata.yaml (HOME_NET, interface)."
echo "    2) Run ./scripts/setup-configs.sh to copy configs into /etc."
echo "    3) Access Netdata at: http://<VM_IP>:19999 (after firewall allows it)."
