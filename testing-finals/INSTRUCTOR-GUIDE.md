# Instructor Guide - How to Test Final Project Security Implementation

Panduan ini menjelaskan bagaimana menguji implementasi security hardening student menggunakan automated testing script.

---

## 📋 Overview

Script testing suite ini dirancang untuk comprehensive validation dari security hardening yang telah diimplementasikan pada student Ubuntu Server. Testing mencakup:

1. **Firewall Effectiveness** - Verify hanya port 22 & 80 yang open
2. **SSH Hardening** - Verify root login disabled dan rate limiting active
3. **Database Isolation** - Verify MariaDB tidak accessible eksternal
4. **Port Scan Detection** - Verify alert system merespons scanning
5. **DDoS Mitigation** - Verify SYN flood dan ICMP rate limiting
6. **Web Application** - Verify services running normally

---

## 🛠️ Setup Instructions

### Prerequisites

#### On Instructor/Tester Machine:
```bash
# Install required testing tools
sudo apt-get update
sudo apt-get install -y nmap curl iputils-ping openssh-client sshpass

# Verify installations
which nmap curl ping ssh sshpass
```

#### Network Setup:
- Both machines connected to same network (preferably lab network)
- Student VM IP address noted (e.g., 192.168.56.102)
- Network connectivity verified (ping test)

#### Student VM Status:
- Ubuntu Server running and accessible
- SSH service active
- Web service (Apache) running
- DVWA deployed
- Firewall rules applied
- Alert system running

---

## 🚀 Testing Workflow

### Step 1: Prepare Testing Environment

```bash
# On tester/instructor machine
cd /path/to/testing-finals

# Make scripts executable
chmod +x security-test-suite.sh
chmod +x monitor-target-alerts.sh

# Verify scripts
ls -la *.sh
```

### Step 2: Get Student VM IP Address

```bash
# Ask student for their VM's IP address
# Or get from network tools:
nmap -sn 192.168.56.0/24 | grep "Nmap scan"

# Example output: 192.168.56.102 (student VM)
```

### Step 3: Open Two Terminal Windows

**Terminal 1 (on Student VM):**
```bash
# Connect to student VM
ssh amikom@192.168.56.102  # or student's username/IP

# Run monitoring script (with sudo)
sudo ./monitor-target-alerts.sh
# Or with auto mode:
sudo ./monitor-target-alerts.sh -auto
```

**Terminal 2 (on Tester/Instructor Machine):**
```bash
# Run the security test suite
./security-test-suite.sh 192.168.56.102
```

---

## 📊 Understanding Test Results

### Console Output During Testing

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
SECURITY TESTING SUITE FOR FINAL PROJECT VALIDATION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[INFO] Checking target host connectivity...
[PASS] Target host 192.168.56.102 is reachable

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FIREWALL EFFECTIVENESS TESTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[TEST] Firewall: Verifying SSH port 22 is accessible
[PASS] SSH port 22 is accessible
[TEST] Firewall: Verifying HTTP port 80 is accessible
[PASS] HTTP port 80 is accessible
...
```

### Interpreting Results

| Status | Meaning | Action |
|--------|---------|--------|
| **PASS** | Test requirement met | ✓ Implementation correct |
| **FAIL** | Test requirement not met | ✗ Need to troubleshoot |
| **SKIP** | Test tool not available | ⚠ Optional, can rerun with tool |
| **INFO** | Informational message | ℹ Provides context |

### Key Pass Criteria

For project to pass validation:
- ✅ Firewall tests: ALL PASS
- ✅ SSH Hardening: ALL PASS
- ✅ Database Isolation: PASS
- ✅ Port Scan Detection: PASS + Alerts captured
- ✅ DDoS Mitigation: ALL PASS
- ✅ Web Application: ALL PASS

**Success Rate Target: ≥90%**

---

## 📈 Analyzing Reports

### Automatic Report Generation

Script generates 3 reports automatically:

#### 1. Console Summary
```
RESULTS SUMMARY:
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 91%
```

#### 2. Log File (`/tmp/security-test-TIMESTAMP.log`)
```
Full transcript of all tests with timestamps
Useful for troubleshooting and detailed analysis
```

#### 3. JSON Report (`/tmp/security-test-report-TIMESTAMP.json`)
```json
{
  "test_suite": "Final Project Security Testing",
  "summary": {
    "total": 12,
    "passed": 11,
    "failed": 1,
    "success_rate": "91%"
  },
  "results": [...]
}
```

#### 4. Text Summary (`/tmp/security-test-summary-TIMESTAMP.txt`)
```
Machine-readable format for documentation
Easy to paste into assessment report
```

---

## 🔍 Verifying Port Scan Detection

### What Should Happen:

1. **Tester Machine runs**: Port scan test in script
2. **Port Scan Detected**: portscan-monitor on target VM detects it
3. **Alert Generated**: Alert logged to `/var/log/portscan-alert.log`
4. **Telegram Notification**: Alert sent to configured Telegram (if setup)

### Verification Steps:

#### In Target VM Terminal (where monitoring running):
```
[ALERT] Alert: Possible port scan detected from 192.168.56.1
[ALERT] Alert: SYN scan pattern detected - possible Nmap activity
[ALERT] Alert: 15 TCP SYN packets in 2 seconds from external source
```

#### In Target VM, Check Alert Log:
```bash
ssh amikom@TARGET_IP
tail -20 /var/log/portscan-alert.log

# Output example:
[2026-07-10 14:32:10] Alert: Possible port scan from 192.168.56.1
[2026-07-10 14:32:11] SYN scan pattern detected
[2026-07-10 14:32:12] Telegram alert sent
```

#### In Target VM, Check Service Status:
```bash
ssh amikom@TARGET_IP
sudo systemctl status portscan-monitor
sudo journalctl -u portscan-monitor -n 20
```

### Expected Behavior During Port Scan Test:
- ✓ tcpdump captures packets
- ✓ portscan-monitor detects pattern
- ✓ Alert logged to file
- ✓ Telegram notification sent (if configured)
- ✓ Alert appears in monitoring script output

---

## 🎯 Assessment Rubric

### Firewall Tests (Weight: 30%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| Port 22 Open | PASS | PASS | FAIL | FAIL |
| Port 80 Open | PASS | PASS | FAIL | FAIL |
| Blocked Ports | PASS | PASS | FAIL | FAIL |
| Nmap Scan | PASS (5 points) | PASS (3 points) | SKIP (0 points) | FAIL (-5 points) |

### SSH Hardening Tests (Weight: 20%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| Root Login | PASS | PASS | INFO | FAIL |
| Auth Attempts | PASS | PASS | WARNING | FAIL |

### Database Isolation (Weight: 15%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| Port 3306 Blocked | PASS | PASS | INFO | FAIL |

### Port Scan Detection (Weight: 20%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| Scan Triggered | PASS | PASS | SKIP | FAIL |
| Alerts Captured | Yes (10 pts) | Yes (7 pts) | Partial (3 pts) | No (0 pts) |
| Alert Logged | Real-time | Logged | Delayed | Not logged |

### DDoS Mitigation (Weight: 10%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| SYN Handling | PASS | PASS | WARNING | FAIL |
| ICMP Limiting | PASS | PASS | WARNING | FAIL |

### DDoS Mitigation (Weight: 5%)

| Criterion | Excellent | Good | Fair | Poor |
|-----------|-----------|------|------|------|
| Web Service | PASS | PASS | WARNING | FAIL |
| DVWA Access | PASS | PASS | WARNING | FAIL |

---

## 🛠️ Troubleshooting Common Issues

### Issue: "Connection refused" for port 22 or 80

**Diagnosis:**
```bash
# On tester machine
nmap -p 22,80 192.168.56.102
ss -tlnp | grep -E "22|80"  # Check if listening
```

**Solution:**
- Verify firewall rules are applied: `sudo iptables -S | grep -E "22|80"`
- Restart services: `sudo systemctl restart ssh apache2`
- Check if rules saved: `sudo iptables-save`

### Issue: Port 3306 is accessible (Database exposure)

**Diagnosis:**
```bash
nc -zv 192.168.56.102 3306
ss -tlnp | grep 3306
```

**Solution:**
- Check MySQL binding: `sudo mysql -e "SELECT @@bind_address;"`
- Should be `127.0.0.1` or `localhost`
- Firewall rule missing: Re-apply firewall rules

### Issue: Port scan not triggering alerts

**Diagnosis:**
```bash
# On student VM
sudo systemctl status portscan-monitor
sudo tcpdump -i any "tcp[tcpflags] & tcp-syn != 0" -c 10
```

**Solution:**
- Start service: `sudo systemctl start portscan-monitor`
- Check portscan-monitor script: `cat /opt/portscan-monitor.sh`
- Verify interface name (may be enp0s3 or enp0s8)
- Check alert log: `tail -f /var/log/portscan-alert.log`

### Issue: Nmap test is skipped

**Solution:**
- Install nmap on tester machine: `sudo apt-get install nmap`
- Script will auto-run nmap test if available

### Issue: SSH root login test is inconclusive

**Note:** This is NORMAL without valid credentials. 
- Verification can be done manually on target: `grep PermitRootLogin /etc/ssh/sshd_config.d/*`
- Configuration check: `sudo sshd -T | grep permitrootlogin`

---

## 📚 Complete Testing Checklist

### Before Testing Session

- [ ] Tester machine ready with tools installed
- [ ] Student VM running and accessible
- [ ] Network connectivity verified (ping works)
- [ ] Student IP address noted
- [ ] SSH access to student VM available
- [ ] Script files are executable (`chmod +x *.sh`)
- [ ] Monitoring script accessible on student VM

### During Testing

- [ ] Terminal 1: Student VM monitoring script running
- [ ] Terminal 2: Tester script started
- [ ] Monitor both outputs simultaneously
- [ ] Watch for alerts appearing in student VM terminal
- [ ] Note any unexpected behaviors
- [ ] Timing observations (how quickly alerts trigger)

### After Testing

- [ ] Collect all test reports
- [ ] Review JSON report
- [ ] Compare against rubric
- [ ] Document any findings
- [ ] Archive captures from monitoring script
- [ ] Provide feedback to student

### Evidence Collection

Save the following for documentation:
```bash
# Create a directory for evidence
mkdir assessment-evidence-DATE

# Copy test reports
cp /tmp/security-test-*.{log,txt,json} assessment-evidence-DATE/

# From student VM, copy alert logs
scp amikom@192.168.56.102:/tmp/alert-capture-*/MONITORING-REPORT.txt assessment-evidence-DATE/
scp amikom@192.168.56.102:/var/log/portscan-alert.log assessment-evidence-DATE/

# Archive everything
tar -czf assessment-evidence-DATE.tar.gz assessment-evidence-DATE/
```

---

## 📝 Sample Assessment Report

```
FINAL PROJECT ASSESSMENT REPORT
Student: [Name]
Date: 2026-07-10
Assessment Method: Automated Security Testing Suite

EXECUTIVE SUMMARY
The student's implementation demonstrates strong understanding of security
hardening principles with comprehensive implementation of firewall, SSH
hardening, database isolation, and alert systems.

TEST RESULTS
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 92%

DETAILED FINDINGS

1. Firewall Effectiveness [30/30 points]
   - Port 22 (SSH): PASS ✓
   - Port 80 (HTTP): PASS ✓
   - Unauthorized Ports: PASS ✓
   - Nmap Scan: PASS ✓
   
2. SSH Hardening [18/20 points]
   - Root Login Disabled: PASS ✓
   - Auth Attempts Limited: PASS ✓
   
3. Database Isolation [15/15 points]
   - Port 3306 Blocked: PASS ✓
   
4. Port Scan Detection [18/20 points]
   - Scan Triggered: PASS ✓
   - Alerts Captured: Partial (detected but with delay) ⚠
   
5. DDoS Mitigation [9/10 points]
   - SYN Flood Handling: PASS ✓
   - ICMP Rate Limiting: WARNING (minimal responses)
   
6. Web Application [5/5 points]
   - Web Service: PASS ✓
   - DVWA Access: PASS ✓

TOTAL SCORE: 92/100

STRENGTHS
- Firewall configuration is properly implemented and effective
- SSH hardening correctly prevents root access
- Database is properly isolated from external access
- Web services functioning normally

AREAS FOR IMPROVEMENT
- Port scan detection has slight delay in alert generation
- ICMP rate limiting could be more aggressive

RECOMMENDATION
✓ PASS - Implementation meets all core requirements
```

---

## 📞 Support & Contact

For questions about the testing suite:
- Review TESTING-GUIDE.md for detailed test explanations
- Check script comments for implementation details
- Verify network connectivity before testing
- Ensure all prerequisites are installed

---

**Document Version**: 1.0
**Last Updated**: 2026-07-10
**For**: Final Project Keamanan Data Assessment

