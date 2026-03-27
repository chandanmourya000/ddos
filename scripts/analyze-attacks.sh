#!/usr/bin/env bash

LOG="/var/log/suricata/eve.json"

echo "Top attacking IPs:"
jq -r '.src_ip' $LOG | sort | uniq -c | sort -nr | head

echo ""
echo "Attack signatures:"
jq -r '.alert.signature' $LOG | sort | uniq -c | sort -nr
