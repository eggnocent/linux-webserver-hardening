# Validation Matrix Final Project Keamanan Data

| Requirement | Implementasi | Evidence |
|---|---|---|
| Baseline system | Identitas sistem, kernel, user, network, service aktif, dan port listen | evidence/01-hostnamectl.txt, evidence/02-kernel.txt, evidence/03-current-user.txt, evidence/04-user-groups.txt, evidence/05-ip-addr.txt, evidence/06-ip-route.txt, evidence/08-running-services.txt, evidence/09-listening-ports.txt |
| Baseline scan | Nmap lokal sebelum hardening | scans/01-baseline-local-nmap.txt |
| Tools wajib | iptables-persistent, gpg, sqlmap, tcpdump, nmap, curl | evidence/16-iptables-version.txt, evidence/17-gpg-version.txt, evidence/18-sqlmap-version.txt, evidence/19-tcpdump-version.txt, evidence/20-nmap-version.txt, evidence/21-curl-version.txt |
| Apache web service | Apache aktif dan DVWA dapat diakses melalui HTTP | evidence/10-apache-status.txt, evidence/11-dvwa-http-header.txt, evidence/12-webroot-list.txt, evidence/13-dvwa-list.txt |
| MariaDB/MySQL | MariaDB aktif dan hanya listen pada localhost | evidence/14-mariadb-status.txt, evidence/15-mariadb-listen.txt |
| Disable root SSH | SSH root login dinonaktifkan dengan PermitRootLogin no | evidence/22-ssh-effective-config.txt, evidence/23-ssh-hardening-file.txt, evidence/39-current-ssh-effective-config.txt |
| SSH hardening | MaxAuthTries 3, LoginGraceTime 30, X11Forwarding no, PubkeyAuthentication yes | evidence/22-ssh-effective-config.txt, evidence/23-ssh-hardening-file.txt, evidence/39-current-ssh-effective-config.txt |
| Firewall default deny | iptables INPUT DROP dan FORWARD DROP | evidence/34-iptables-after.txt, evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt, evidence/41-current-iptables-list.txt |
| Stateful firewall | ESTABLISHED,RELATED diizinkan dan INVALID packet di-drop | evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt, evidence/41-current-iptables-list.txt |
| Allow SSH | Port 22/tcp diizinkan untuk akses SSH | evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt, scans/full-port-after-hardening.txt |
| Allow HTTP | Port 80/tcp diizinkan untuk web service | evidence/35-iptables-after.rules, evidence/36-http-test-after-firewall.txt, evidence/40-current-iptables-save.txt, scans/full-port-after-hardening.txt |
| Block unauthorized ports | Port selain SSH dan HTTP terfilter dari host eksternal | scans/full-port-after-hardening.txt |
| MariaDB tidak terekspos eksternal | Port 3306 tidak muncul pada full port scan dari Kali Linux | scans/full-port-after-hardening.txt |
| Mitigasi DDoS dasar | SYN_FLOOD chain, rate limit TCP SYN, dan ICMP rate limit | evidence/34-iptables-after.txt, evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt |
| Anti-spoofing | Drop source address tidak valid seperti 127.0.0.0/8 di non-loopback, 0.0.0.0/8, multicast, dan reserved | evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt |
| Firewall logging | Rule LOG dengan prefix FINALPROJECT-DROP | evidence/34-iptables-after.txt, evidence/35-iptables-after.rules, evidence/40-current-iptables-save.txt |
| Firewall persistence | netfilter-persistent aktif dan rules tersimpan | evidence/37-netfilter-persistent-status.txt, evidence/40-current-iptables-save.txt |
| IPv6 handling | IPv6 dinonaktifkan atau dibuktikan tidak menjadi jalur exposure pada environment lab | evidence/42-ipv6-disabled.txt, evidence/43-ip6tables-save.txt |
| Backup web | Backup direktori /var/www/html ke /backup/web | scripts/backup-web-gpg.sh, evidence/24-backup-web-list.txt, evidence/25-backup-web-log.txt |
| Enkripsi backup | Backup dienkripsi menggunakan GnuPG AES256 | scripts/backup-web-gpg.sh, evidence/24-backup-web-list.txt, evidence/25-backup-web-log.txt, evidence/26-restore-test-content.txt |
| Restore test | File backup berhasil didekripsi dan isi arsip dapat dibaca | evidence/26-restore-test-content.txt |
| Backup otomatis | Cron job backup tersedia dan backup non-interaktif berhasil dijalankan | evidence/27-cron-backup-web.txt, evidence/28-cron-status.txt, evidence/44-backup-noninteractive-log.txt, evidence/45-backup-cron-log.txt |
| Telegram alert | Script Telegram alert tersedia dan test alert tercatat | scripts/telegram-alert.sh, evidence/29-telegram-test-log.txt |
| Port scan detection | Portscan monitor mendeteksi TCP SYN scan dan mencatat alert | scripts/portscan-monitor.sh, evidence/31-portscan-monitor-status.txt, evidence/32-portscan-alert-log.txt |
| Monitoring service | portscan-monitor berjalan sebagai systemd service | evidence/31-portscan-monitor-status.txt |
| External Nmap service scan | Scan dari Kali Linux membuktikan hanya SSH dan HTTP yang terbuka | scans/full-port-after-hardening.txt |
| Full TCP port scan | Full port scan dari Kali Linux menunjukkan 65533 port filtered dan hanya 22/80 open | scans/full-port-after-hardening.txt |
| SQLMap evidence | SQLMap pada DVWA membuktikan endpoint SQLi dan DBMS MariaDB terdeteksi | scans/03-sqlmap-dvwa-sqli.txt |
| Health check awal | Health check status akhir sistem | evidence/38-health-check.txt |
| Health check setelah audit | Health check ulang setelah pelengkapan evidence | evidence/46-health-check-after-audit-fix.txt |
| Rollback firewall | Script rollback tersedia untuk recovery jika firewall mengunci akses | scripts/rollback-firewall.sh |
| Evidence dan script | Struktur evidence, scans, reports, logs, dan scripts tersedia | evidence/, scans/, reports/, logs/, scripts/ |
