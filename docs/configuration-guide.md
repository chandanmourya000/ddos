# Configuration Guide

## 1. Architecture overview

- **VM1 – Kali (Attacker)**: Runs hping3 / Slowloris to generate attacks.
- **VM2 – Ubuntu Gateway (this project)**: Runs Suricata + Fail2Ban + Netdata.
- **VM3 – Web Server**: Simple web app or nginx/Apache.

Traffic flow:

```text
Kali (VM1)  -->  VM2 (gateway: Suricata + Fail2Ban)  -->  VM3 (web server)
```

## 2. Suricata configuration

Project file: `suricata/suricata.yaml`

Key points:
- `HOME_NET` is the internal subnet of VM3 (e.g. `192.168.100.0/24`).
- Logs go to `/var/log/suricata/` (eve.json + fast.log).
- Custom rules are in `suricata/ddos.rules` and included via `rule-files`.
- `af-packet` interface should match your external interface (e.g. `ens33`).

Custom rules in `ddos.rules` detect:
- SYN flood.
- HTTP GET flood.
- UDP flood.

## 3. Fail2Ban configuration

Project files:
- `fail2ban/jail.local` – defines `suricata-ddos` jail, reads `/var/log/suricata/eve.json`.
- `fail2ban/suricata-ddos.conf` – regex patterns for Suricata alert signatures.

Flow:
1. Suricata logs an alert into `eve.json`.
2. Fail2Ban matches the alert using `suricata-ddos.conf`.
3. Failures exceed threshold → Fail2Ban bans the source IP using iptables.

## 4. Runtime commands (for demo)

### Suricata

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml -v
sudo tail -f /var/log/suricata/fast.log
sudo tail -f /var/log/suricata/eve.json
```

### Fail2Ban

```bash
sudo fail2ban-client status
sudo fail2ban-client status suricata-ddos
sudo iptables -L
```

### Attack simulation

- See `attack-simulation/hping3-tests.sh` and `attack-simulation/slowloris-tests.sh`.
- Or run `./scripts/attack-test.sh <TARGET_IP>` for quick instructions.

## 5. Monitoring

Netdata automatically collects system metrics and is accessed at:

```text
http://<VM2_IP>:19999
```

Use it to show CPU, RAM, and network spikes during attacks.
