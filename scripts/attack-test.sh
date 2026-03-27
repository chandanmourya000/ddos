#!/usr/bin/env bash
# Helper script to guide a basic SYN flood test using hping3.
# This does NOT automatically run hping3 on a remote Kali box; it just
# shows the exact command you can run from Kali or this VM.

set -e

TARGET_IP="$1"

if [[ -z "$TARGET_IP" ]]; then
  echo "Usage: $0 <target_ip_of_web_server_or_gateway>" >&2
  echo "Example: $0 192.168.100.2" >&2
  exit 1
fi

echo "[+] SYN flood test helper"
echo

cat << MSG
From your Kali VM (or from this VM if hping3 is installed), run:

  sudo hping3 -S -p 80 --flood $TARGET_IP

This sends a TCP SYN flood to port 80 on $TARGET_IP.

While the attack is running, on the gateway (VM2) you should:
  1) Watch Suricata alerts:
       sudo tail -f /var/log/suricata/fast.log
       sudo tail -f /var/log/suricata/eve.json
  2) Watch Fail2Ban jail status:
       sudo fail2ban-client status suricata-ddos
  3) Check iptables for banned IPs:
       sudo iptables -L

Press Ctrl+C to stop hping3 on Kali when you are done.
MSG
