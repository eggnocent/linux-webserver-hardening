# 🎯 Testing Suite - Setup & Quick Reference

Generated: 2026-07-10

---

## ✅ What We've Created

### Scripts (Ready to Use)
- ✅ **security-test-suite.sh** (19 KB, executable)
  - Menjalankan security tests komprehensif dari tester machine
  - Target: Student VM IP address
  - Output: Console + Log files + JSON report

- ✅ **monitor-target-alerts.sh** (17 KB, executable)
  - Monitor real-time alerts pada student VM saat testing
  - Capture firewall activity, port scan alerts, system metrics
  - Output: Alert logs + Metrics + Monitoring report

### Documentation (Complete)
- ✅ **README.md** - Overview & quick start guide
- ✅ **TESTING-GUIDE.md** - Detailed test explanations & manual commands
- ✅ **INSTRUCTOR-GUIDE.md** - Assessment guide & rubric untuk dosen
- ✅ **SETUP-SUMMARY.md** - File ini (quick reference)

---

## 🚀 Cara Menggunakan (Step-by-Step)

### ⏰ Timeline
- **T-0**: Persiapan (5 menit)
- **T+5**: Monitoring start (1 menit setup di target VM)
- **T+6**: Testing start (5-7 menit execution)
- **T+13**: Analysis (3-5 menit hasil review)

### 1️⃣ Hari H, sebelum dosen tiba

```bash
# Pastikan VM sudah running dan firewall aktif
ssh amikom@192.168.56.102  # Test connectivity
sudo systemctl status portscan-monitor  # Verify alert system

# Copy testing scripts ke folder accessible (opsional)
cp testing-finals/*.sh ~/Desktop/
chmod +x ~/Desktop/*.sh
```

### 2️⃣ Saat dosen tiba - Dua Terminal Setup

**TERMINAL 1 (di Laptop Dosen/Tester):**
```bash
cd ~/Desktop/  # atau folder manapun anda copy script

# Jalankan testing
./security-test-suite.sh 192.168.56.102
# (Tunggu sampai selesai, ~5-7 menit)
```

**TERMINAL 2 (di Student VM/Your Laptop ke VM):**
```bash
# Login ke VM
ssh amikom@192.168.56.102

# Jalankan monitoring (gunakan TERMINAL 2 ini)
sudo ./monitor-target-alerts.sh -auto
# (Ini akan monitor selama testing berlangsung)
```

### 3️⃣ Output yang Akan Terlihat

#### Dari Terminal 1 (Testing Script):
```
[INFO] Checking target host connectivity...
[PASS] Target host 192.168.56.102 is reachable

FIREWALL EFFECTIVENESS TESTS
[PASS] SSH port 22 is accessible
[PASS] HTTP port 80 is accessible
[PASS] Firewall: All unauthorized ports blocked
...
[PASS] Web service is responding (HTTP 200)

RESULTS SUMMARY:
  Total Tests: 12
  Passed: 11
  Failed: 1
  Success Rate: 92%
```

#### Dari Terminal 2 (Monitoring):
```
PRE-FLIGHT CHECKS
[OK] Running as root
[OK] portscan-monitor service is ACTIVE
[OK] Alert log file exists
[OK] Firewall rules loaded (35 rules)

MONITORING...
[MONITOR] Load: 0.45 | Memory: 24.3% | Network: 1024,2048
[ALERT] Alert: Possible port scan from 192.168.56.1
[ALERT] SYN scan pattern detected
[ALERT] Telegram alert sent successfully
...
```

### 4️⃣ Setelah Testing Selesai

```bash
# Dilihat dari hasil di Terminal 1:
# Atau manual check dari tester machine:
cat /tmp/security-test-summary-*.txt
jq . /tmp/security-test-report-*.json

# Archive hasil untuk dokumentasi:
tar -czf final-project-assessment-DATE.tar.gz \
  /tmp/security-test-*.{log,txt,json}
```

---

## 📊 Expected Results

### Firewall Tests (Harus PASS semua)
```
[PASS] SSH port 22 is accessible ✓
[PASS] HTTP port 80 is accessible ✓
[PASS] Firewall: All unauthorized ports blocked ✓
[PASS] Firewall comprehensive test: Only ports 22 and 80 are open ✓
```

### SSH Hardening Tests (Harus PASS)
```
[PASS] SSH: Root login is disabled or restricted ✓
[PASS] SSH: Server still responsive after multiple auth attempts ✓
```

### Database Isolation (Harus PASS)
```
[PASS] MariaDB port 3306 is not externally accessible ✓
```

### Port Scan Detection (PASS + Alert)
```
[PASS] Port Scan Detection: Test completed (verify alerts on target VM) ✓
[ALERT] Alert: Possible port scan from 192.168.56.1 (di Terminal 2)
```

### DDoS Mitigation (Harus PASS)
```
[PASS] DDoS Mitigation: Server responsive to connection attempts ✓
[PASS] DDoS Mitigation: ICMP responses received (rate limiting active) ✓
```

### Web Application (Harus PASS)
```
[PASS] Web service is responding (HTTP 200) ✓
[PASS] DVWA is accessible (HTTP 200) ✓
```

---

## 🎤 Presentasi Kepada Dosen

### Saat Testing Berlangsung, Jelaskan:

> "Bapak/Ibu, berikut ini adalah automated security testing yang kami buat untuk memvalidasi implementasi hardening. Testing ini akan:

1. **Test firewall** - verifikasi hanya port 22 & 80 yang terbuka
2. **Test SSH hardening** - verifikasi root login disabled & rate limiting
3. **Test database isolation** - verifikasi MariaDB hanya accessible localhost
4. **Test port scan detection** - trigger scan dan lihat alert system merespons
5. **Test DDoS mitigation** - verifikasi SYN flood & ICMP protection
6. **Test web service** - verifikasi Apache dan DVWA running

Testing ini non-destructive dan hanya melakukan connection attempts dan monitoring."

### Saat Alert Muncul di Terminal 2:

> "Bapak/Ibu bisa lihat di monitoring console - alert system kami mendeteksi port scan yang sedang dikirim dari tester machine, dan langsung log ke file. Ini membuktikan detection system kami aktif."

### Saat Results Muncul:

> "Hasil testing menunjukkan 92% success rate. Firewall effectiveness, SSH hardening, dan database isolation semuanya PASS. Alert system juga berfungsi dan mendeteksi port scan."

---

## 📋 Pre-Testing Checklist

Sebelum dosen datang, verifikasi:

- [ ] VM Ubuntu running
- [ ] SSH accessible: `ssh amikom@192.168.56.102`
- [ ] Firewall aktif: `sudo iptables -S | grep DROP`
- [ ] Alert system running: `sudo systemctl status portscan-monitor`
- [ ] Web service running: `curl http://localhost/`
- [ ] DVWA accessible: `curl http://localhost/DVWA`
- [ ] Scripts executable: `ls -la testing-finals/*.sh` (harus ada `x`)
- [ ] Network stable: `ping google.com`

---

## ⚠️ Potential Issues & Quick Fixes

### "Connection refused" error
```bash
# Quick fix:
ssh amikom@192.168.56.102
sudo systemctl restart ssh apache2
sudo systemctl restart portscan-monitor
```

### Script won't run
```bash
chmod +x security-test-suite.sh
chmod +x monitor-target-alerts.sh
```

### Can't access monitoring script on VM
```bash
# Copy file ke home directory
scp testing-finals/monitor-target-alerts.sh amikom@192.168.56.102:~/
ssh amikom@192.168.56.102 "chmod +x ~/monitor-target-alerts.sh"
```

### Port 3306 showing as open (shouldn't be)
```bash
# On VM, check binding:
sudo mysql -e "SELECT @@bind_address;"
# Should output: 127.0.0.1 or localhost

# If not, edit /etc/mysql/mariadb.conf.d/50-server.cnf:
# [mysqld]
# bind-address = 127.0.0.1
```

---

## 🎓 Technical Talking Points (Untuk Presentasi)

Kalau dosen nanya, ini jawaban yang bisa diberikan:

**Q: "Bagaimana cara Anda memastikan hanya port 22 & 80 terbuka?"**
> A: Kami menggunakan iptables dengan default-deny policy. Setiap INPUT rule harus explicit ACCEPT. Firewall rules disimpan di `/etc/iptables/rules.v4` dan dimuat otomatis via netfilter-persistent.

**Q: "Bagaimana SSH hardening Anda?"**
> A: Kami konfigurasi `/etc/ssh/sshd_config.d/99-final-project-hardening.conf` dengan:
> - `PermitRootLogin no` - root login disabled
> - `MaxAuthTries 3` - limit failed attempts
> - `LoginGraceTime 30` - timeout connection
> - `X11Forwarding no` - disable X11

**Q: "Bagaimana sistem alert bekerja?"**
> A: Kami menggunakan tcpdump untuk capture TCP SYN packets. Portscan-monitor service mendeteksi pattern yang mencurigakan dan log ke `/var/log/portscan-alert.log`. Telegram integration juga bisa mengirim notifikasi real-time.

**Q: "Bagaimana backup encryption Anda?"**
> A: Backup script menggunakan GPG symmetric encryption dengan AES256. File `/var/www/html` di-tar, compress, dan encrypt menjadi `.tar.gz.gpg`. Tersimpan di `/backup/web` dan di-backup otomatis via cron setiap hari.

**Q: "Bagaimana DDoS mitigation Anda?"**
> A: Kami implementasi:
> - SYN_FLOOD chain untuk limit incoming TCP SYN
> - ICMP rate limiting (5 per detik)
> - tcp_syncookies kernel parameter
> - Connection state tracking (ESTABLISHED,RELATED)

---

## 📁 File Locations Reference

### Di Student VM:
```
/home/amikom/final-project-security/testing-finals/
├── monitor-target-alerts.sh          ← Run ini (dengan sudo)
├── README.md
├── TESTING-GUIDE.md
└── INSTRUCTOR-GUIDE.md
```

### Di Tester/Dosen Machine:
```
~/Desktop/testing-finals/
├── security-test-suite.sh            ← Run ini
├── README.md
├── TESTING-GUIDE.md
└── INSTRUCTOR-GUIDE.md
```

### Results Generated:
```
/tmp/
├── security-test-TIMESTAMP.log       ← Full log
├── security-test-report-TIMESTAMP.json ← Machine-readable
├── security-test-summary-TIMESTAMP.txt ← Human-readable
└── alert-capture-TIMESTAMP/          ← Monitoring data
    ├── MONITORING-REPORT.txt
    ├── portscan-alert-final.log
    └── system-metrics-during-test.txt
```

---

## 🎯 Success Criteria

Testing suite dianggap **BERHASIL** jika:

✅ **Firewall Tests**: 4/4 PASS (all ports correct)
✅ **SSH Hardening**: 2/2 PASS (root login disabled + rate limiting)
✅ **Database Isolation**: 1/1 PASS (port 3306 not exposed)
✅ **Port Scan Detection**: PASS (alerts captured)
✅ **DDoS Mitigation**: 2/2 PASS (SYN flood + ICMP protection)
✅ **Web Application**: 2/2 PASS (services running)

**Success Rate: ≥90% = PASS** 🎉

---

## 📞 Help References

### Jika ada pertanyaan saat testing:

1. **Tentang test specifics** → Baca TESTING-GUIDE.md (detailed explanations)
2. **Tentang assessment** → Baca INSTRUCTOR-GUIDE.md (rubric & scoring)
3. **Tentang original requirements** → Baca soal.md (assignment details)
4. **Tentang troubleshooting** → Lihat section "Troubleshooting" di TESTING-GUIDE.md

---

## ✨ Pro Tips

1. **Backup hasil testing**: Segera copy `/tmp/security-test-*` files before VM shutdown
2. **Screenshot output**: Screenshot both console outputs untuk dokumentasi
3. **Document timing**: Catat berapa lama alert muncul setelah scan dimulai
4. **Multiple runs**: Boleh run testing berkali-kali untuk consistent results
5. **Network isolation**: Pastikan tidak ada traffic dari VM lain yang interfere

---

## 🎬 Demo Order (untuk presentasi):

1. **Show the scripts** (display kode di terminal)
2. **Start monitoring** (run monitor-target-alerts.sh)
3. **Start testing** (run security-test-suite.sh)
4. **Watch alerts** (show real-time alerts in monitoring console)
5. **Show results** (display final summary & JSON report)
6. **Explain findings** (discuss what each test validates)

**Total duration**: ~15-20 menit untuk demo + discussion

---

## 📝 Documentation Checklist

Untuk presentasi final project, siapkan:

- [ ] Print TESTING-GUIDE.md
- [ ] Print INSTRUCTOR-GUIDE.md
- [ ] Simpan test results (JSON + text report)
- [ ] Screenshot dari console output
- [ ] Screenshot dari monitoring alerts
- [ ] Archive semua files dalam tar.gz
- [ ] Prepare talking points (lihat section "Technical Talking Points")

---

**Status**: ✅ READY FOR TESTING

Semua scripts dan dokumentasi sudah siap. Anda tinggal:
1. Verifikasi VM running & firewall aktif
2. Siap-siapkan dua terminal
3. Run testing saat dosen datang
4. Jelaskan results dengan confidence

**Good luck untuk presentation! 🚀**

---

Last Updated: 2026-07-10
