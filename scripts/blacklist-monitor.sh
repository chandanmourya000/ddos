#!/bin/bash

LOG="/home/ubuntu/Desktop/ddos/logs/banned-ips.log"
BLACKLIST="/home/ubuntu/Desktop/ddos/firewall/blacklist.txt"
THRESHOLD=3
IPTABLES="/sbin/iptables"

touch "$LOG" "$BLACKLIST"

awk '{print $NF}' "$LOG" | sort | uniq -c | while read count ip
do
    if [ -n "$ip" ] && [ "$count" -ge "$THRESHOLD" ]; then

        grep -q "$ip" "$BLACKLIST"
        if [ $? -ne 0 ]; then

            echo "Permanently blocking $ip"

            $IPTABLES -C INPUT -s "$ip" -j DROP 2>/dev/null
            if [ $? -ne 0 ]; then
                $IPTABLES -I INPUT -s "$ip" -j DROP
            fi

            echo "$(date) - $ip" >> "$BLACKLIST"
        fi
    fi
done
