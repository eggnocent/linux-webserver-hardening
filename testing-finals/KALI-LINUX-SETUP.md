# Testing dari Kali Linux - Panduan Lengkap

**Skenario**: Anda menjalankan testing suite dari Kali Linux Anda yang sudah terhubung di jaringan yang sama dengan target Ubuntu VM.

---

## ✅ Prerequisites Check

### 1. Network Connectivity

```bash
# Verifikasi IP Kali Linux
ip addr show
# Cari interface yang aktif (biasanya eth0, wlan0, atau tun0)

# Ping target VM
ping 192.168.56.102  # Ganti dengan IP target VM Anda
# Expected: replies (berarti network OK)

# Optional: Check network range
ifconfig
# atau
ip addr
```

### 2. Tools Yang Diperlukan (Seharusnya sudah ada di Kali)

```bash
# Verify semua tools tersedia
which nmap
which curl
which ping
which ssh
which sshpass
which nc

# Atau check semuanya sekaligus
for tool in nmap curl ping ssh sshpass nc; do
    echo -n "$tool: "
    which $tool || echo "NOT FOUND"
done
```

### 3. Install Tool Yang Mungkin Hilang (Jarang terjadi di Kali)

```bash
# Update package list
sudo apt-get update

# Install if missing
sudo apt-get install -y nmap curl iputils-ping openssh-client sshpass netcat-openbsd

# Verify again
which nmap curl ping ssh sshpass
```

---

## 🚀 Quick Setup (3 Steps)

### Step 1: Transfer Script ke Kali Linux

**Option A - Via git clone (Recommended):**
```bash
# Jika sudah di git repository
cd ~
git clone <repo-url> final-project-testing
cd final-project-testing/testing-finals/
```

**Option B - Via SCP (Manual):**
```bash
# Dari Kali Linux, copy dari student VM
scp -r amikom@192.168.56.102:~/final-project-security/testing-finals/ ~/

# Atau dari machine lain
scp security-test-suite.sh user@kali-ip:~/testing-finals/
```

**Option C - Direct Copy (Jika Anda punya file sudah):**
```bash
# Copy file yang sudah ada
cp /path/to/security-test-suite.sh ~/testing-finals/
cp /path/to/monitor-target-alerts.sh ~/testing-finals/
```

### Step 2: Make Scripts Executable

```bash
cd ~/testing-finals/
chmod +x *.sh
ls -lah *.sh  # Verify (harus ada 'x' di permissions)
```

### Step 3: Verify Target VM Connectivity

```bash
# Test SSH access ke target VM
ssh amikom@192.168.56.102 "echo 'Connected!'"

# Test web service
curl -s http://192.168.56.102 | head -5

# Test port accessibility
nc -zv 192.168.56.102 22
nc -zv 192.168.56.102 80
```

---

## 🎯 Testing Workflow dari Kali Linux

### Terminal 1: Start Monitoring di Target VM

```bash
# SSH ke target VM
ssh amikom@192.168.56.102

# Jalankan monitoring script (dengan sudo)
sudo ./monitor-target-alerts.sh -auto
# atau
sudo ~/final-project-security/testing-finals/monitor-target-alerts.sh -auto

# Output akan show:
# PRE-FLIGHT CHECKS
# [OK] Running as root
# [OK] portscan-monitor service is ACTIVE
# MONITORING...
# (Biarkan berjalan, monitoring selama testing)
```

### Terminal 2: Run Testing Suite dari Kali Linux

```bash
# Di Kali Linux
cd ~/testing-finals/

# Jalankan testing dengan IP target
./security-test-suite.sh 192.168.56.102

# Script akan:
# 1. Check connectivity
# 2. Run firewall tests
# 3. Run SSH hardening tests
# 4. Run database isolation tests
# 5. Trigger port scan (untuk alert detection)
# 6. Run DDoS mitigation tests
# 7. Run web application tests
# 8. Generate reports

# Tunggu sampai selesai (~5-7 menit)
```

---

## 📊 Expected Output

### From Terminal 1 (Target VM - Monitoring)

```
╔════════════════════════════════════════════════════════════════╗
║           TARGET VM SECURITY MONITORING - 14:32:10             ║
╚════════════════════════════════════════════════════════════════╝

[OK] portscan-monitor service: ACTIVE
[OK] tcpdump monitoring: ACTIVE (PID 1234)

Alert Log Status:
  Total alerts logged: 3

Last 3 alerts:
  [2026-07-10 14:32:05] Alert: Possible port scan from 192.168.56.1
  [2026-07-10 14:32:06] SYN scan pattern detected
  [2026-07-10 14:32:07] Telegram alert sent

Firewall Activity:
  Packets dropped by firewall: 145

Active Connections:
  ESTABLISHED connections: 2

Monitoring Info:
  Elapsed: 120s / 300s
  Next refresh: in 10 seconds
```

### From Terminal 2 (Kali Linux - Testing)

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SECURITY TESTING SUITE FOR FINAL PROJECT VALIDATION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[INFO] Checking target host connectivity...
[PASS] Target host 192.168.56.102 is reachable

FIREWALL EFFECTIVENESS TESTS
[PASS] SSH port 22 is accessible
[PASS] HTTP port 80 is accessible
[PASS] Firewall: All unauthorized ports blocked
[PASS] Firewall comprehensive test: Only ports 22 and 80 are open

SSH HARDENING TESTS
[PASS] SSH: Root login is disabled or restricted
[PASS] SSH: Server still responsive after multiple auth attempts

DATABASE ISOLATION TESTS
[PASS] MariaDB port 3306 is not externally accessible

PORT SCAN DETECTION TESTS
[PASS] Port Scan Detection: Test completed (verify alerts on target VM)

DDoS MITIGATION TESTS
[PASS] DDoS Mitigation: Server responsive to connection attempts
[PASS] DDoS Mitigation: ICMP responses received (rate limiting active)

WEB APPLICATION TESTS
[PASS] Web service is responding (HTTP 200)
[PASS] DVWA is accessible (HTTP 200)

RESULTS SUMMARY:
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 92%
```

---

## 📁 Kali Linux File Locations

### Where to Put Scripts

```bash
# Option 1: Home directory
~/testing-finals/
├── security-test-suite.sh
├── monitor-target-alerts.sh
└── (documentation)

# Option 2: Desktop (untuk easy access)
~/Desktop/testing-finals/

# Option 3: Custom directory
/opt/security-testing/
```

### Where Results Are Saved

```bash
# Automatically saved to:
/tmp/security-test-TIMESTAMP.log           # Full log
/tmp/security-test-report-TIMESTAMP.json   # JSON report
/tmp/security-test-summary-TIMESTAMP.txt   # Text summary

# View results
cat /tmp/security-test-summary-*.txt
jq . /tmp/security-test-report-*.json

# Archive results
tar -czf security-test-results-$(date +%Y%m%d).tar.gz /tmp/security-test-*
```

---

## 🛠️ Advantages of Testing from Kali Linux

✅ **All tools pre-installed** - nmap, curl, nc, ssh, etc sudah ada
✅ **Advanced networking** - Network tools lebih lengkap
✅ **Professional environment** - Built for penetration testing
✅ **Better documentation** - Tools well-documented di Kali
✅ **Easy to run alongside** - Bisa run multiple tools simultaneously
✅ **Port scanning** - nmap sudah optimized di Kali

---

## 🔍 Network Discovery (Kalau lupa IP target)

Kalau Anda lupa IP target VM Anda:

```bash
# Scan network range (replace dengan network Anda)
nmap -sn 192.168.56.0/24

# Output:
# Nmap scan report for 192.168.56.1
# Nmap scan report for 192.168.56.102  ← Probably your VM
# Nmap scan report for 192.168.56.103

# Atau lebih spesifik:
arp-scan -l | grep -i amikom
```

---

## 🚀 Advanced Testing Options

### Option 1: Run Tests with Custom Parameters

```bash
# Default monitoring duration (300 seconds = 5 minutes)
./security-test-suite.sh 192.168.56.102

# Kalau ingin test spesifik port:
nmap -p 22,80,3306 192.168.56.102
```

### Option 2: Continuous Testing (Multiple Runs)

```bash
# Run testing 3 kali dengan interval 10 detik
for i in {1..3}; do
    echo "=== Run $i ==="
    ./security-test-suite.sh 192.168.56.102
    sleep 10
done
```

### Option 3: Extract Specific Test Results

```bash
# Lihat hanya firewall tests
cat /tmp/security-test-summary-*.txt | grep -A 5 "FIREWALL"

# Lihat hanya failed tests
cat /tmp/security-test-*.log | grep "FAIL"

# Count results
cat /tmp/security-test-*.log | grep -c "PASS"
cat /tmp/security-test-*.log | grep -c "FAIL"
```

### Option 4: Real-time Monitoring of Results

```bash
# Terminal 3 (optional): Monitor results as they're generated
watch -n 2 'ls -lah /tmp/security-test-* 2>/dev/null | tail -5'

# Atau tail the log in real-time
tail -f /tmp/security-test-*.log
```

---

## ⚠️ Troubleshooting from Kali Linux

### Issue: "Command not found" errors

```bash
# Solution: Install missing tools
sudo apt-get install -y nmap curl iputils-ping openssh-client sshpass

# Verify PATH
echo $PATH
which nmap
```

### Issue: "Permission denied" when running script

```bash
# Solution: Make executable
chmod +x security-test-suite.sh
chmod +x monitor-target-alerts.sh

# Verify
ls -lah *.sh
```

### Issue: "Connection refused" to target VM

```bash
# Check connectivity
ping 192.168.56.102
ssh amikom@192.168.56.102 "whoami"

# Check firewall on Kali
sudo iptables -L -n | grep 22

# Check target VM
ssh amikom@192.168.56.102 "sudo systemctl status ssh"
```

### Issue: "nmap: command not found" in script

```bash
# Install nmap if missing (rare on Kali)
sudo apt-get install nmap

# Verify
nmap --version
which nmap
```

### Issue: Monitoring script errors on target VM

```bash
# SSH to target and check
ssh amikom@192.168.56.102

# Verify monitor-target-alerts.sh exists
ls -lah ~/monitor-target-alerts.sh

# Make executable
chmod +x ~/monitor-target-alerts.sh

# Try running directly
sudo bash ~/monitor-target-alerts.sh
```

---

## 📋 Complete Kali Linux Workflow

### Pre-Testing (Day Before)

```bash
# 1. Verify network connectivity
ping 192.168.56.102

# 2. Copy scripts to Kali
scp -r amikom@192.168.56.102:~/final-project-security/testing-finals/ ~/

# 3. Make scripts executable
chmod +x ~/testing-finals/*.sh

# 4. Verify scripts work
./testing-finals/security-test-suite.sh 192.168.56.102 --help
# (if script supports --help, atau just dry-run)

# 5. Test SSH connectivity
ssh amikom@192.168.56.102 "echo Test successful"

# 6. Create results directory
mkdir -p ~/security-test-results/
```

### Testing Day (H-Day)

```bash
# Terminal 1: SSH to target VM
ssh amikom@192.168.56.102
sudo ./testing-finals/monitor-target-alerts.sh -auto
# (Biarkan running)

# Terminal 2: Run testing dari Kali
cd ~/testing-finals/
./security-test-suite.sh 192.168.56.102
# (Tunggu selesai, ~5-7 menit)

# Terminal 3 (optional): Monitor live results
tail -f /tmp/security-test-*.log
```

### Post-Testing

```bash
# 1. Copy results to safe location
cp /tmp/security-test-* ~/security-test-results/
cp /tmp/alert-capture-*/* ~/security-test-results/

# 2. Archive results
tar -czf ~/security-test-results-final.tar.gz ~/security-test-results/

# 3. Generate summary
echo "Test Results Summary:" > ~/TEST-SUMMARY.txt
cat /tmp/security-test-summary-*.txt >> ~/TEST-SUMMARY.txt

# 4. View results
cat ~/TEST-SUMMARY.txt
```

---

## 🎤 Presenting Results from Kali Linux

### Setup untuk Demo

```bash
# Arrange 3 windows:
# 1. Target VM terminal (monitoring running)
# 2. Kali Linux terminal (testing results)
# 3. Optional: Results browser

# Use tmux atau split screens untuk lihat keduanya
tmux new-session -d -s testing
tmux send-keys -t testing "ssh amikom@192.168.56.102" Enter
tmux send-keys -t testing "sudo ./monitor-target-alerts.sh -auto" Enter
tmux split-window -t testing
tmux send-keys -t testing "cd ~/testing-finals" Enter
tmux send-keys -t testing "./security-test-suite.sh 192.168.56.102" Enter
```

### Show to Instructor

```bash
# 1. Show Kali machine setup
uname -a
which nmap
which curl

# 2. Show target VM IP
ping 192.168.56.102

# 3. Show monitoring alerts in real-time (Terminal 1)
tail -f /var/log/portscan-alert.log

# 4. Show testing results (Terminal 2)
cat /tmp/security-test-summary-*.txt

# 5. Show JSON report (machine-readable)
jq . /tmp/security-test-report-*.json

# 6. Highlight success rate
grep "Success Rate" /tmp/security-test-summary-*.txt
```

---

## ✨ Kali Linux Specific Tips

### Tip 1: Use Kali's Built-in Tools

```bash
# Kali has specialized networking tools
kali-tools-information-gathering  # For extra tools
kali-tools-web-applications       # For web testing

# Already available:
nmap --version           # Advanced scanning
metasploit-framework    # (not needed for this test, but available)
wireshark              # (can capture if needed)
```

### Tip 2: Network Interface Management

```bash
# Check which interface connects to network
ip link show
ip addr show

# Verify connectivity to target
traceroute 192.168.56.102
mtr -r 192.168.56.102  # Better than ping

# Check routing
ip route
```

### Tip 3: Packet Capture (Optional Enhanced Monitoring)

```bash
# Capture packets during test (Terminal 3, optional)
sudo tcpdump -i eth0 -w test-capture.pcap host 192.168.56.102

# After test, analyze
sudo tcpdump -r test-capture.pcap | head -20

# This shows exactly what traffic was sent/received
```

### Tip 4: Performance Optimization

```bash
# Run tests faster (parallel where possible)
# Script already optimized, but if needed:
time ./security-test-suite.sh 192.168.56.102  # Measure time

# Disable unneeded services on Kali if resource-constrained
# (usually not needed unless VM is very limited)
```

---

## 📊 Sample Kali Linux Test Session

```bash
# Complete session from start to finish:

$ cd ~/testing-finals/

$ ls -lah
total 96K
-rwxrwxr-x security-test-suite.sh
-rwxrwxr-x monitor-target-alerts.sh
-rw-rw-r-- README.md
-rw-rw-r-- TESTING-GUIDE.md
-rw-rw-r-- INSTRUCTOR-GUIDE.md
-rw-rw-r-- SETUP-SUMMARY.md

$ ping 192.168.56.102 -c 2
PING 192.168.56.102 (192.168.56.102) 56(84) bytes of data.
64 bytes from 192.168.56.102: icmp_seq=1 ttl=64 time=1.23 ms
64 bytes from 192.168.56.102: icmp_seq=2 ttl=64 time=1.01 ms
2 packets transmitted, 2 received, 0% packet loss

$ ssh amikom@192.168.56.102 "sudo systemctl status portscan-monitor | grep active"
     Active: active (running)

$ ./security-test-suite.sh 192.168.56.102

[INFO] Checking target host connectivity...
[PASS] Target host 192.168.56.102 is reachable

FIREWALL EFFECTIVENESS TESTS
[PASS] SSH port 22 is accessible
[PASS] HTTP port 80 is accessible
[PASS] Firewall: All unauthorized ports blocked
...

RESULTS SUMMARY:
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 92%

JSON report saved to: /tmp/security-test-report-20260710_143010.json

$ cat /tmp/security-test-summary-*.txt | tail -10

Test execution complete with 92% success rate!
```

---

## 🎯 Summary - Kali Linux Testing

| Aspect | Details |
|--------|---------|
| **Setup Time** | ~5 minutes |
| **Testing Time** | ~5-7 minutes |
| **Total Duration** | ~15 minutes |
| **Tools Available** | All pre-installed ✅ |
| **Network** | Must be connected to same network |
| **Advantage** | Professional penetration testing platform |
| **Results** | Same as any other Linux system |

---

## 🚀 Quick Reference Commands

```bash
# Setup
cd ~/testing-finals/
chmod +x *.sh

# Pre-test
ping 192.168.56.102
ssh amikom@192.168.56.102 "whoami"

# Run monitoring (Terminal 1 - on target VM)
ssh amikom@192.168.56.102
sudo ./monitor-target-alerts.sh -auto

# Run testing (Terminal 2 - on Kali)
./security-test-suite.sh 192.168.56.102

# View results (Terminal 2 - on Kali)
cat /tmp/security-test-summary-*.txt
jq . /tmp/security-test-report-*.json

# Archive (Terminal 2 - on Kali)
tar -czf results.tar.gz /tmp/security-test-*
```

---

**Ready to test from Kali Linux! 🎯**

Kali Linux adalah platform yang ideal untuk security testing. Semua tools sudah ada, tinggal jalankan!

Pertanyaan atau butuh klarifikasi lebih lanjut?

