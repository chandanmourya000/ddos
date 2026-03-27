# Netdata monitoring notes

Netdata is installed by `scripts/install.sh` and gives a live dashboard at:

    http://<VM2_IP>:19999

Useful charts to show during your DDoS demo:

- **CPU** – spikes when Suricata inspects packets or during heavy attacks.
- **RAM** – overall memory usage under load.
- **Network interfaces (ens33/ens37 or similar)** – clear traffic spikes when running hping3.
- **Load** – overall system stress during DDoS.

Make sure your firewall allows port 19999, for example:

```bash
sudo iptables -A INPUT -p tcp --dport 19999 -j ACCEPT
```

Then open the dashboard from your host browser.
