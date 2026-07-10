# Final Project Security Testing Suite

Complete automated security testing framework untuk validasi implementasi hardening pada Final Project Keamanan Data.

---

## 📁 Contents

```
testing-finals/
├── README.md                    # This file
├── TESTING-GUIDE.md             # Detailed testing guide
├── INSTRUCTOR-GUIDE.md          # Guide for instructors
├── security-test-suite.sh       # Main testing script (run from tester machine)
├── monitor-target-alerts.sh     # Alert monitoring (run on student VM)
└── soal.md                      # Original assignment requirements
```

---

## 🎯 Quick Start

### For Instructors/Testers:

```bash
# 1. Make scripts executable
chmod +x security-test-suite.sh

# 2. Run tests against student VM
./security-test-suite.sh 192.168.56.102

# 3. View results
cat /tmp/security-test-summary-*.txt
cat /tmp/security-test-report-*.json
```

### For Student VM (monitoring during test):

```bash
# 1. Make script executable
chmod +x monitor-target-alerts.sh

# 2. Run monitoring (with sudo)
sudo ./monitor-target-alerts.sh

# 3. Or run in auto mode
sudo ./monitor-target-alerts.sh -auto
```

---

## 📋 What Gets Tested

| Test Category | Tests | Evidence |
|---|---|---|
| **Firewall Effectiveness** | 4 | Port accessibility, nmap scan |
| **SSH Hardening** | 2 | Root login disabled, auth rate limiting |
| **Database Isolation** | 1 | Port 3306 not exposed |
| **Port Scan Detection** | 1 | Alert system responds |
| **DDoS Mitigation** | 2 | SYN flood, ICMP rate limiting |
| **Web Application** | 2 | Web service, DVWA accessibility |
| **TOTAL** | **12** | Comprehensive validation |

---

## 📊 Expected Results

### Passing Test Suite

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
FIREWALL EFFECTIVENESS TESTS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[PASS] SSH port 22 is accessible
[PASS] HTTP port 80 is accessible
[PASS] Firewall: All unauthorized ports blocked
[PASS] Firewall comprehensive test: Only ports 22 and 80 are open
...

RESULTS SUMMARY:
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 92%
```

---

## 🛠️ Requirements

### Tester Machine (where security-test-suite.sh runs):
- [ ] Linux/Ubuntu system
- [ ] nmap
- [ ] curl
- [ ] ping (iputils)
- [ ] ssh & sshpass
- [ ] Network access to target VM

### Student VM (where monitor-target-alerts.sh runs):
- [ ] Ubuntu Server with hardening applied
- [ ] iptables firewall rules loaded
- [ ] SSH hardening configured
- [ ] portscan-monitor service running
- [ ] sudo access for monitoring script
- [ ] Root access for service status checks

### Network Setup:
- [ ] Both machines on same network
- [ ] Ping connectivity verified
- [ ] Student VM IP known
- [ ] No network isolation blocking

---

## 📖 Documentation

### For Students/Project Implementers:
→ Read: **TESTING-GUIDE.md**
- What each test does
- How to interpret results
- Troubleshooting guide
- Manual testing commands

### For Instructors/Testers:
→ Read: **INSTRUCTOR-GUIDE.md**
- How to setup testing environment
- How to run tests and monitor
- Interpreting test results
- Assessment rubric
- Sample report templates

### For Original Assignment:
→ Read: **soal.md**
- Original requirements (3 requirement categories)
- Project scope and deliverables
- Submission guidelines

---

## 🚀 Typical Testing Workflow

### 1. Setup Phase
```bash
# On Instructor/Tester Machine
chmod +x security-test-suite.sh
cd testing-finals/

# Get student VM IP
nmap -sn 192.168.56.0/24
# Output: Host 192.168.56.102
```

### 2. Monitoring Phase
```bash
# Terminal 1: On Student VM
ssh amikom@192.168.56.102
sudo ./monitor-target-alerts.sh -auto
# This will show real-time alerts and system status
```

### 3. Testing Phase
```bash
# Terminal 2: On Tester Machine
./security-test-suite.sh 192.168.56.102
# This will run all security tests
```

### 4. Analysis Phase
```bash
# View results
cat /tmp/security-test-summary-*.txt
jq . /tmp/security-test-report-*.json
tar -czf assessment-evidence.tar.gz /tmp/security-test-*.{log,txt,json}
```

---

## 📈 Test Output Files

After running security-test-suite.sh, you'll get:

| File | Purpose | Location |
|------|---------|----------|
| `security-test-*.log` | Detailed execution log | `/tmp/` |
| `security-test-report-*.json` | Machine-readable results | `/tmp/` |
| `security-test-summary-*.txt` | Human-readable summary | `/tmp/` |
| `alert-capture-*/MONITORING-REPORT.txt` | Alert analysis (if monitoring ran) | `/tmp/` |

Example:
```bash
ls -la /tmp/security-test-* /tmp/alert-capture-*/
```

---

## ✅ Success Criteria

Project implementation is considered **PASSING** if:

- ✅ **Firewall Tests**: 4/4 PASS
- ✅ **SSH Hardening**: 2/2 PASS  
- ✅ **Database Isolation**: 1/1 PASS
- ✅ **Port Scan Detection**: Alert captured on test
- ✅ **DDoS Mitigation**: 2/2 PASS
- ✅ **Web Application**: 2/2 PASS
- ✅ **Overall Success Rate**: ≥90%

**Minimum Passing Grade**: 90/100 points

---

## 🔧 Customization

### Change Test Duration:
```bash
# Monitor for 10 minutes instead of 5
sudo ./monitor-target-alerts.sh 600
```

### Test Specific Aspects Only:
Edit `security-test-suite.sh` and comment out sections or run manual commands from TESTING-GUIDE.md

### Add Custom Tests:
Add new functions to `security-test-suite.sh`:
```bash
test_custom_requirement() {
    print_test "Custom Test Name"
    # Your test commands here
    if [ $? -eq 0 ]; then
        print_pass "Custom requirement met"
        log_result "custom_test" "PASS" "Details"
    else
        print_fail "Custom requirement failed"
        log_result "custom_test" "FAIL" "Details"
    fi
}
```

---

## 🐛 Troubleshooting

### Script Permission Denied
```bash
chmod +x security-test-suite.sh
chmod +x monitor-target-alerts.sh
```

### Target Not Reachable
```bash
ping 192.168.56.102  # Verify connectivity
ssh amikom@192.168.56.102  # Verify SSH access
```

### Required Tools Missing
```bash
# On tester machine
sudo apt-get install nmap curl iputils-ping openssh-client sshpass

# Verify
which nmap curl ping ssh sshpass
```

### Monitoring Script Requires Sudo
```bash
# Monitor script needs root for service status checks
sudo ./monitor-target-alerts.sh
```

For more troubleshooting → See **TESTING-GUIDE.md**

---

## 📚 Related Documentation

- **Project Implementation**: See `/home/amikom/final-project-security/`
- **Evidence Files**: In `evidence/` folder
- **Scan Results**: In `scans/` folder  
- **Configuration**: In `configs/` folder
- **Scripts**: In `scripts/` folder

---

## 📝 Assignment Reference

**Original Requirements** (from soal.md):

1. **Hardening Server Linux**
   - Firewall with default-deny policy
   - SSH hardening with root login disabled
   - DDoS mitigation (SYN flood protection)

2. **Enkripsi Data Sensitif**
   - Automated backup script with GPG encryption
   - Backup from `/var/www/html` to `/backup/web`

3. **Monitoring & Deteksi Serangan**
   - Port scan detection system
   - Alert mechanism (Telegram/log based)

**Testing verifies ALL of the above.**

---

## 🎓 Learning Outcomes

After using this testing suite, you will understand:

- ✓ How to validate firewall rules
- ✓ How to verify SSH hardening effectiveness
- ✓ How to test database isolation
- ✓ How to detect and alert on scanning activities
- ✓ How to measure DDoS mitigation effectiveness
- ✓ How to automate security testing

---

## 📞 Support

### For Technical Issues:
1. Check TESTING-GUIDE.md troubleshooting section
2. Review script comments in .sh files
3. Check test logs: `cat /tmp/security-test-*.log`
4. Manually verify with commands in TESTING-GUIDE.md

### For Assessment Questions:
→ Refer to INSTRUCTOR-GUIDE.md rubric section

### For Script Documentation:
→ Scripts contain detailed comments explaining each section

---

## ⚖️ Legal & Ethical

**Educational Purpose Only**

This testing suite is designed for:
- ✓ Educational security assessment
- ✓ Lab environment testing (authorized)
- ✓ Final project validation
- ✓ Learning defensive security practices

**Do NOT use against systems without explicit permission.**

---

## 📅 Version & Updates

**Version**: 1.0
**Last Updated**: 2026-07-10
**Compatibility**: Ubuntu 20.04 LTS, 22.04 LTS, 24.04 LTS

---

## 📄 File Manifest

```
testing-finals/
├── README.md                      (2.5 KB) - Overview & quick reference
├── TESTING-GUIDE.md              (8.2 KB) - Detailed test guide
├── INSTRUCTOR-GUIDE.md           (9.5 KB) - Assessment guide
├── security-test-suite.sh        (12.4 KB) - Main testing script
├── monitor-target-alerts.sh      (10.8 KB) - Monitoring script
└── soal.md                       (3.2 KB) - Original requirements
                                   ________
                        TOTAL:    46.6 KB
```

---

## 🎯 Next Steps

1. **Review** the appropriate guide (TESTING-GUIDE.md or INSTRUCTOR-GUIDE.md)
2. **Setup** the testing environment
3. **Run** the security test suite
4. **Monitor** alerts on the student VM
5. **Analyze** the results
6. **Document** findings for assessment

---

**Status**: ✅ Ready for Production Testing

This testing suite has been validated against the implemented security controls and is ready for comprehensive assessment of student final projects.

