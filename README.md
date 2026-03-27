## DDoS Protection Project (`ddos-protection-project`)

This repository turns your manual DDoS detection lab (Suricata + Fail2Ban + Netdata + hping3) into a **clean, reproducible project**.

A new user should be able to clone this repo, run a few scripts, and get a working DDoS detection environment on Ubuntu.

### Project structure

```text
ddos-protection-project/
│
├── suricata/
│   ├── suricata.yaml          # main Suricata config
│   └── ddos.rules             # custom DDoS detection rules
│
├── fail2ban/
│   ├── jail.local             # Fail2Ban jail using Suricata logs
│   └── suricata-ddos.conf     # Fail2Ban filter for Suricata alerts
│
├── scripts/
│   ├── install.sh             # install Suricata, Fail2Ban, Netdata, hping3
│   ├── setup-configs.sh       # copy configs into /etc and restart services
│   ├── start-suricata.sh      # start Suricata and tail fast.log
│   ├── start-fail2ban.sh      # restart Fail2Ban and show jail status
│   └── attack-test.sh         # show hping3 SYN flood command and log checks
│
├── monitoring/
│   └── netdata-notes.md       # how to use Netdata dashboards in the demo
│
├── attack-simulation/
│   ├── hping3-tests.sh        # collection of hping3 example commands
│   └── slowloris-tests.sh     # notes for Slowloris-style HTTP attack
│
├── logs/                      # (optional) place captured log samples here
│
├── architecture/              # (optional) place diagrams / explanations here
│
├── docs/
│   ├── installation-guide.md  # step-by-step installation
│   └── configuration-guide.md # explains how components work together
│
└── README.md
```

---

### How to install

From a fresh Ubuntu VM (VM2 gateway):

```bash
git clone <this-repo-url> ddos-protection-project
cd ddos-protection-project
chmod +x scripts/*.sh attack-simulation/*.sh

# Install Suricata, Fail2Ban, Netdata, hping3
sudo ./scripts/install.sh

# Copy project configs into /etc and restart services
sudo ./scripts/setup-configs.sh
```

At this point:
- Suricata is using `suricata/suricata.yaml` and `suricata/ddos.rules`.
- Fail2Ban is using `fail2ban/jail.local` and `fail2ban/suricata-ddos.conf`.
- Netdata is running and can be reached at `http://<VM2_IP>:19999` (if firewall allows it).

See `docs/installation-guide.md` for more detail.

---

### How to run detection

Start/verify Suricata and Fail2Ban using the helper scripts:

```bash
# Start Suricata and watch alerts
sudo ./scripts/start-suricata.sh

# (In another terminal) restart Fail2Ban and show jail status
sudo ./scripts/start-fail2ban.sh
```

You can also run the usual commands directly:

```bash
sudo suricata -T -c /etc/suricata/suricata.yaml -v
sudo tail -f /var/log/suricata/fast.log
sudo fail2ban-client status suricata-ddos
sudo iptables -L
```

---

### How to simulate attacks

Use the helper script to get a ready-to-run SYN flood command:

```bash
./scripts/attack-test.sh <TARGET_IP>
# Example:
./scripts/attack-test.sh 192.168.100.2
```

This prints the exact `hping3` command you can run from Kali or from this VM (if you installed hping3 here):

```bash
sudo hping3 -S -p 80 --flood <TARGET_IP>
```

Additional example commands are in:
- `attack-simulation/hping3-tests.sh`
- `attack-simulation/slowloris-tests.sh`

During the attack you should:
- Watch Suricata logs (`fast.log`, `eve.json`).
- Watch Fail2Ban jail status and iptables bans.

---

### How to monitor with Netdata

Netdata is installed by `scripts/install.sh`. To use it:

1. Make sure your firewall allows port 19999 on VM2, e.g.:
   ```bash
   sudo iptables -A INPUT -p tcp --dport 19999 -j ACCEPT
   ```
2. From your host browser, open:
   ```text
   http://<VM2_IP>:19999
   ```
3. Use the charts described in `monitoring/netdata-notes.md` (CPU, RAM, network, load) to show the effect of DDoS traffic and mitigation.

---

### Architecture summary

Typical 3-VM lab:

- **VM1 – Kali (Attacker)**: runs hping3 / Slowloris.
- **VM2 – Ubuntu (Gateway)**: runs this project (Suricata + Fail2Ban + Netdata).
- **VM3 – Web Server**: simple web app behind the gateway.

Traffic path:

```text
Kali (VM1)  -->  VM2 (gateway: Suricata + Fail2Ban)  -->  VM3 (web server)
```

Suricata detects DDoS patterns, Fail2Ban reads Suricata logs and bans attacker IPs via iptables, and Netdata visualizes system and traffic behaviour during normal traffic and under attack.
