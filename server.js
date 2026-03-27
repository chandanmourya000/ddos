const express = require("express");
const { exec, spawn } = require("child_process");

const app = express();
app.use(express.static("public"));
app.use(express.json());

/* =========================
   1. Setup Config
========================= */

app.post("/setup-configs",(req,res)=>{
exec("sudo ./scripts/setup-configs.sh",(error,stdout,stderr)=>{
if(error) return res.send("Setup failed");
res.send("Security configuration applied successfully");
})
})


/* =========================
   2. Firewall
========================= */

app.post("/firewall",(req,res)=>{
exec("sudo ./scripts/firewall-protection.sh",(error,stdout,stderr)=>{
if(error) return res.send("Firewall failed");
res.send("Firewall protection enabled");
})
})

app.get("/firewall-rules",(req,res)=>{
exec("sudo iptables -L",(error,stdout,stderr)=>{
res.send(stdout);
})
})


/* =========================
   3. Suricata IDS
========================= */

app.post("/start-suricata",(req,res)=>{
exec("sudo ./scripts/start-suricata.sh",(error,stdout,stderr)=>{
if(error) return res.send("Suricata failed");
res.send("Suricata started successfully");
})
})

app.get("/suricata-alerts",(req,res)=>{
exec("sudo tail -n 20 /var/log/suricata/fast.log",(error,stdout,stderr)=>{
res.send(stdout);
})
})


/* Live Suricata Alerts */

app.get('/live-suricata', (req, res) => {

res.setHeader('Content-Type','text/event-stream');
res.setHeader('Cache-Control','no-cache');
res.setHeader('Connection','keep-alive');

const tail = spawn('sudo',['tail','-f','/var/log/suricata/fast.log']);

tail.stdout.on('data',(data)=>{
res.write(`data: ${data.toString()}\n\n`);
});

req.on('close',()=>{
tail.kill();
});

});


/* =========================
   4. Fail2Ban
========================= */

app.post("/start-fail2ban",(req,res)=>{
exec("sudo ./scripts/start-fail2ban.sh",(error,stdout,stderr)=>{
if(error) return res.send("Fail2Ban failed");
res.send("Fail2Ban started successfully");
})
})

app.get("/fail2ban-status",(req,res)=>{
exec("sudo fail2ban-client status",(error,stdout,stderr)=>{
res.send(stdout);
})
})

app.get("/suricata-jail",(req,res)=>{
exec("sudo fail2ban-client status suricata-ddos",(error,stdout,stderr)=>{
res.send(stdout);
})
})

app.get("/banned-ips",(req,res)=>{
exec("cat logs/banned-ips.log",(error,stdout,stderr)=>{
res.send(stdout);
})
})


/* Unban IP */
/*
app.post("/unban-ip",(req,res)=>{

const ip = req.body.ip;

exec(`sudo fail2ban-client set suricata-ddos unbanip ${ip}`,(error,stdout,stderr)=>{
if(error) return res.send("Failed to unban IP");
res.send(`IP ${ip} unbanned`);
})

}) */



app.post("/unban-ip", (req, res) => {
    const ip = req.body.ip?.trim();

    const ipRegex =
        /^(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)\.(25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)$/;

    if (!ip || !ipRegex.test(ip)) {
        return res.status(400).send("Invalid IP address");
    }

    const logfile = "/home/ubuntu/Desktop/ddos/logs/banned-ips.log";

    // Step 1: Unban from Fail2Ban
    exec(`sudo fail2ban-client set suricata-ddos unbanip ${ip}`, (error) => {
        if (error) {
            console.error("Unban Error:", error.message);
            return res.status(500).send("Failed to unban IP");
        }

        // Step 2: Remove matching line from log file
        exec(`sed -i '/${ip}/d' ${logfile}`, (sedError) => {
            if (sedError) {
                console.error("Log Remove Error:", sedError.message);
                return res.status(500).send(`IP ${ip} unbanned, but failed to remove from log`);
            }

            res.send(`IP ${ip} unbanned and removed from log`);
        });
    });
});
/* Permanent Ban */

app.get("/permanent-bans", (req, res) => {
  exec("cat firewall/blacklist.txt", (error, stdout, stderr) => {
    if (error) {
      return res.send("No permanent banned IPs yet.");
    }
    res.send(stdout);
  });
});


/* =========================
   Server Start
========================= */

app.listen(3000,()=>{
console.log("Security dashboard running on port 3000");
});
