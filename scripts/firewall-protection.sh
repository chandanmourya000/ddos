#!/usr/bin/env bash
# Advanced firewall protections against DDoS attacks

if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo"
  exit 1
fi

echo "Applying SYN flood protection..."
iptables -A INPUT -p tcp --syn -m limit --limit 30/s --limit-burst 100 -j ACCEPT
iptables -A INPUT -p tcp --syn -j DROP

echo "Applying ICMP flood protection..."
iptables -A INPUT -p icmp -m limit --limit 10/s -j ACCEPT
iptables -A INPUT -p icmp -j DROP

echo "Applying connection limit protection..."
iptables -A INPUT -p tcp -m connlimit --connlimit-above 50 -j DROP

echo "Firewall protections applied."
