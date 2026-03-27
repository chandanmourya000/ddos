# Installation Guide

This guide assumes:
- You are on **Ubuntu 22.04** (VM2 – DDoS gateway).
- You cloned this repo to `~/ddos-protection-project` (adjust paths if different).

## 1. Make scripts executable

```bash
cd ~/ddos-protection-project
chmod +x scripts/*.sh attack-simulation/*.sh
```

## 2. Install required packages

```bash
sudo ./scripts/install.sh
```

This installs:
- **Suricata** – intrusion detection system.
- **Fail2Ban** – bans attacking IPs based on logs.
- **Netdata** – live system monitoring.
- **hping3** – traffic/attack generator (can also run from Kali).

## 3. Apply project configs

```bash
sudo ./scripts/setup-configs.sh
```

This copies:
- `suricata/suricata.yaml` → `/etc/suricata/suricata.yaml`
- `suricata/ddos.rules`     → `/etc/suricata/rules/ddos.rules`
- `fail2ban/jail.local`     → `/etc/fail2ban/jail.local`
- `fail2ban/suricata-ddos.conf` → `/etc/fail2ban/filter.d/suricata-ddos.conf`

Then it restarts Suricata and Fail2Ban.

## 4. Start services (optional helpers)

You can use the helper scripts:

```bash
sudo ./scripts/start-suricata.sh
sudo ./scripts/start-fail2ban.sh
```

## 5. Access Netdata

Ensure firewall allows port 19999, then open:

```text
http://<VM2_IP>:19999
```

See `monitoring/netdata-notes.md` for what to show in your demo.
