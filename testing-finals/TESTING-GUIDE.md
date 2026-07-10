# Security Testing Guide - Final Project Validation

## 📋 Overview

Script ini dirancang untuk mengvalidasi implementasi security hardening pada Ubuntu server yang telah dikonfigurasi. Testing dilakukan dari machine lain (tester machine) yang terhubung ke network yang sama dengan target server.

**Purpose**: Memverifikasi bahwa semua requirement keamanan telah diimplementasikan dengan benar:
- Firewall effectiveness (hanya port 22 & 80 open)
- SSH hardening (PermitRootLogin disabled, MaxAuthTries limit)
- Database isolation (MariaDB tidak accessible dari eksternal)
- Port scan detection (sistem alert mendeteksi scanning)
- DDoS mitigation (SYN flood & ICMP rate limiting)

---

## 🛠️ Prerequisites

### Di Machine Tester (yang menjalankan script):

```bash
# Install required tools
sudo apt-get update
sudo apt-get install -y nmap curl iputils-ping openssh-client sshpass

# Verify installations
nmap --version
curl --version
ping -V
sshpass -V
```

### Network Requirements:
- Tester machine dan target VM harus terhubung di network yang sama
- Firewall di tester machine harus allow outbound connections
- Target VM harus running dan network accessible

---

## 🚀 Quick Start

### Cara Menjalankan Script:

```bash
# 1. Buat script executable
chmod +x security-test-suite.sh

# 2. Jalankan script dengan target IP
./security-test-suite.sh <TARGET_IP>

# Contoh:
./security-test-suite.sh 192.168.56.102
```

### Output yang Akan Dihasilkan:

1. **Console Output**: Real-time hasil setiap test (PASS/FAIL)
2. **Log File**: Detail lengkap di `/tmp/security-test-TIMESTAMP.log`
3. **JSON Report**: Machine-readable format di `/tmp/security-test-report-TIMESTAMP.json`
4. **Summary Report**: Text summary di `/tmp/security-test-summary-TIMESTAMP.txt`

---

## 📊 Test Categories & What They Check

### 1️⃣ FIREWALL EFFECTIVENESS TESTS

**Test 1.1: SSH Port Accessible (Port 22)**
- Memverifikasi port 22 dapat diakses dari network
- Expected: PASS (koneksi berhasil)

**Test 1.2: HTTP Port Accessible (Port 80)**
- Memverifikasi port 80 dapat diakses dari network
- Expected: PASS (koneksi berhasil)

**Test 1.3: Unauthorized Ports Blocked**
- Mencoba akses ke port yang seharusnya blocked:
  - 3306 (MariaDB)
  - 5432 (PostgreSQL)
  - 8080 (Alt Web)
  - 9200 (Elasticsearch)
  - 27017 (MongoDB)
- Expected: PASS (semua port blocked/timeout)

**Test 1.4: Comprehensive Port Scan (Nmap)**
- Full port scan menggunakan nmap
- Expected: PASS (hanya port 22 & 80 open, sisanya filtered)

**Penjelasan Hasil:**
```
PASS = Firewall rules berfungsi dengan benar
FAIL = Ada port yang seharusnya blocked tapi terbuka
```

---

### 2️⃣ SSH HARDENING TESTS

**Test 2.1: Root Login Disabled**
- Mencoba login sebagai root user
- Expected: PASS (login ditolak atau tidak permitted)

**Test 2.2: MaxAuthTries Limit**
- Mengirim multiple failed login attempts
- Memverifikasi server masih responsive setelah beberapa kali gagal
- Expected: PASS (server responsive, rate limiting aktif)

**Penjelasan Hasil:**
```
PASS = SSH hardening rules aktif dan berfungsi
FAIL = SSH configuration tidak sesuai requirement
INFO = Test inconclusive (butuh additional credentials)
```

---

### 3️⃣ DATABASE ISOLATION TESTS

**Test 3.1: MariaDB Not Externally Accessible**
- Mencoba connect ke port 3306 dari network eksternal
- Expected: PASS (timeout/connection refused)

**Penjelasan Hasil:**
```
PASS = Database hanya accessible dari localhost (sesuai requirement)
FAIL = Database port terbuka ke network eksternal (RISK!)
```

---

### 4️⃣ PORT SCAN DETECTION TESTS

**Test 4.1: Trigger Port Scan Detection**
- Menjalankan Nmap SYN scan untuk trigger detection system
- Script akan:
  1. Mengirim SYN scan ke target
  2. Menunggu 3 detik untuk alert system merespons
  3. Mencatat event
  
**Penjelasan Hasil:**
```
PASS = Scan berhasil dijalankan, check target alert logs
SKIP = Nmap tidak tersedia di tester machine
```

**Cara Memverifikasi di Target VM:**
```bash
# Login ke target VM dan check portscan alert logs
tail -f /var/log/portscan-alert.log
# atau
journalctl -u portscan-monitor -n 50 --no-pager
```

---

### 5️⃣ DDoS MITIGATION TESTS

**Test 5.1: SYN Flood Mitigation**
- Mengirim 10 burst connection attempts ke port 22
- Memverifikasi server masih responsive
- Expected: PASS (server berhasil handle burst)

**Test 5.2: ICMP Rate Limiting**
- Mengirim 20 rapid ICMP echo requests
- Expected: PASS (rate limit active, partial responses)

**Penjelasan Hasil:**
```
PASS = DDoS mitigation active dan berfungsi
FAIL = Server tidak responsive atau overwhelmed
WARNING = Response degraded (rate limiting working)
```

---

### 6️⃣ WEB APPLICATION TESTS

**Test 6.1: Web Service Responding**
- HTTP GET request ke root path
- Expected: PASS (HTTP 200 atau 3xx response)

**Test 6.2: DVWA Accessible**
- HTTP GET request ke /DVWA path
- Expected: PASS (HTTP 200 atau 3xx response)

**Penjelasan Hasil:**
```
PASS = Web services running and accessible
FAIL = HTTP service not responding
SKIP = curl tidak tersedia
```

---

## 📈 Interpreting Results

### JSON Report Format:

```json
{
  "test_suite": "Final Project Security Testing",
  "timestamp": "2026-07-10T14:30:00Z",
  "target_host": "192.168.56.102",
  "summary": {
    "total": 12,
    "passed": 11,
    "failed": 1,
    "success_rate": "91%"
  },
  "results": [
    {
      "test": "firewall_ssh_open",
      "status": "PASS",
      "details": "SSH port 22 correctly open"
    },
    {
      "test": "firewall_port_3306",
      "status": "PASS",
      "details": "Port 3306 correctly blocked"
    }
  ]
}
```

### Success Criteria:

| Category | Target | Criteria |
|----------|--------|----------|
| Firewall | 4 tests | All PASS |
| SSH Hardening | 2 tests | All PASS |
| Database Isolation | 1 test | PASS |
| Port Scan Detection | 1 test | PASS (verify alert logs) |
| DDoS Mitigation | 2 tests | All PASS |
| Web Application | 2 tests | All PASS |
| **TOTAL** | **12 tests** | **Success Rate ≥90%** |

---

## 🔍 Troubleshooting

### Firewall Tests Failing

**Issue**: Ports 22 or 80 are not accessible
```bash
# Check on target VM
sudo iptables -S | grep -E "22|80"
sudo systemctl status ufw
sudo systemctl status netfilter-persistent
```

**Issue**: Blocked ports are accessible
```bash
# Check firewall rules on target
sudo iptables -S
sudo iptables -L -n
```

### SSH Tests Failing

**Issue**: Root login test is inconclusive
```bash
# This is normal without credentials
# Manually verify on target:
sudo grep PermitRootLogin /etc/ssh/sshd_config.d/*
```

### Database Tests Failing

**Issue**: Port 3306 is accessible from network
```bash
# Check on target VM
sudo netstat -tulpen | grep 3306
sudo mysql -u root -e "SELECT @@bind_address;"
```

### Port Scan Detection Test

**Issue**: Alerts not appearing
```bash
# Check on target VM if portscan-monitor is running
sudo systemctl status portscan-monitor
sudo journalctl -u portscan-monitor -n 50
tail -f /var/log/portscan-alert.log
```

### DDoS Tests Showing Failures

**Issue**: Server not responsive to connection burst
```bash
# This might indicate DDoS mitigation is TOO aggressive
# Check on target VM:
sudo sysctl -a | grep -E "tcp_syncookies|tcp_max_syn_backlog"
sudo journalctl -k | grep "FINALPROJECT-DROP"
```

---

## 📝 Running Manual Tests

Jika script tidak bisa dijalankan, berikut adalah manual commands untuk setiap test:

### Manual Firewall Testing:

```bash
# Test SSH port 22
nc -zv 192.168.56.102 22

# Test HTTP port 80
nc -zv 192.168.56.102 80

# Test MariaDB port 3306 (should timeout/refuse)
nc -zv 192.168.56.102 3306

# Full port scan
nmap -p- 192.168.56.102
```

### Manual SSH Hardening Testing:

```bash
# Try root login (should fail)
ssh root@192.168.56.102

# Try failed login multiple times
for i in {1..5}; do
  sshpass -p "wrongpass$i" ssh user@192.168.56.102 2>&1 &
done
```

### Manual Port Scan Detection:

```bash
# Trigger SYN scan
nmap -sS -p 1-1000 192.168.56.102

# On target VM, check alerts:
tail -f /var/log/portscan-alert.log
```

### Manual DDoS Testing:

```bash
# SYN flood simulation
for i in {1..10}; do
  timeout 1 bash -c "echo > /dev/tcp/192.168.56.102/22" &
  sleep 0.1
done

# ICMP flood
ping -c 20 -i 0.05 192.168.56.102
```

---

## ⚠️ Important Notes

1. **Non-Destructive**: Script ini hanya melakukan connection attempts dan monitoring, tidak merusak sistem target
2. **Educational Purpose**: Script ini hanya untuk educational testing dalam lab environment
3. **Authorization Required**: Pastikan punya permission dari instructor untuk testing
4. **Alert Triggering**: Port scan detection test akan trigger alerts pada target VM - ini adalah expected behavior
5. **Log Collection**: Semua test results disimpan di `/tmp/` - simpan sebelum VM di-shutdown

---

## 📚 References

### Documentation Files:
- Script source: `security-test-suite.sh`
- Report directory: `/tmp/security-test-*.{log,txt,json}`

### Target VM Evidence:
- Firewall rules: `/etc/iptables/rules.v4`
- SSH config: `/etc/ssh/sshd_config.d/99-final-project-hardening.conf`
- Alert logs: `/var/log/portscan-alert.log`
- Kernel logs: `journalctl -k`

### Command Reference:
```bash
# View all test results
cat /tmp/security-test-summary-*.txt

# Parse JSON report
cat /tmp/security-test-report-*.json | jq .

# Monitor target alerts in real-time
ssh user@TARGET_IP 'journalctl -u portscan-monitor -f'
```

---

## 🎓 Learning Outcomes

Setelah menjalankan testing suite ini, Anda akan memahami:
- ✅ How firewall rules protect against unauthorized access
- ✅ How SSH hardening prevents brute-force attacks
- ✅ How database isolation prevents data exposure
- ✅ How port scan detection identifies reconnaissance attacks
- ✅ How DDoS mitigation handles attack traffic
- ✅ How to validate security controls in your infrastructure

---

**Generated**: 2026-07-10
**For**: Final Project Keamanan Data - Educational Testing
**Disclaimer**: Gunakan script ini hanya untuk authorized security testing pada sistem yang Anda miliki atau punya permission.
