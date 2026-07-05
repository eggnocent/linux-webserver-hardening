# Final Project Keamanan Data - Sistem Keamanan Terintegrasi untuk Server Web

Repository ini berisi artefak final project keamanan data untuk membangun, menguji, dan memvalidasi sistem keamanan terintegrasi pada server web berbasis Linux. Fokus implementasi meliputi hardening akses SSH, firewall default-deny, backup terenkripsi, monitoring port scan, alert Telegram, serta assessment keamanan aplikasi web lab menggunakan DVWA.

## Environment

- Ubuntu Server 24.04 LTS
- Apache
- MariaDB
- DVWA
- Kali Linux
- VirtualBox

## Fitur Implementasi

- SSH Hardening
- iptables firewall default-deny
- GPG encrypted backup
- cron backup
- Telegram alert
- port scan monitoring
- Nmap scan
- SQLMap assessment
- validation matrix
- health check

## Struktur Folder

```text
github-final-project-security/
├── README.md
├── .gitignore
├── scripts/
├── configs/
├── reports/
├── evidence/
├── scans/
├── logs/
└── docs/
```

## Ringkasan Hasil

Berdasarkan hasil validasi, hanya port 22 dan 80 yang terbuka dari full port scan eksternal. Sebanyak 65533 port lain berada pada status filtered. MariaDB tidak terekspos secara eksternal, sehingga akses database tidak terbuka langsung dari jaringan luar. SQLMap berhasil mendeteksi SQL Injection pada DVWA lab sebagai bagian dari assessment legal di environment pengujian.

## Catatan Keamanan

Token, cookie, chat ID, password, dan passphrase telah disanitasi dari salinan repository ini. DVWA hanya digunakan sebagai target lab legal untuk pembelajaran dan validasi kontrol keamanan, bukan untuk aktivitas terhadap sistem pihak ketiga.

## Cara Membaca Evidence

- `evidence/` berisi bukti konfigurasi, status layanan, firewall, cron, backup, dan health check.
- `scans/` berisi hasil pemindaian Nmap dan assessment SQLMap.
- `reports/` berisi ringkasan validasi dan matriks hasil pengujian.
- `logs/` berisi log operasional yang sudah disanitasi untuk kebutuhan dokumentasi.
- `scripts/` berisi script implementasi dan validasi yang digunakan pada lab.
- `configs/` hanya berisi file `.env.example`; konfigurasi asli yang sensitif tidak disertakan.

## Disclaimer

Repository ini hanya untuk environment lab, dokumentasi final project, dan pembelajaran keamanan defensif. Jangan menggunakan script, teknik scanning, atau assessment terhadap sistem yang tidak dimiliki atau tidak memiliki izin eksplisit.
