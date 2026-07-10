Final Project: Sistem Keamanan Terintegrasi untuk Server Web
Tujuan: Implementasi sistem keamanan multi-layer untuk melindungi server web dari ancaman umum.
Deliverables
Laporan Teknis (40%):
Dokumentasi konfigurasi hardening
Hasil scan keamanan + analisis
Skrip enkripsi/backup
Konfigurasi Sistem (40%):
Konfigurasi:
Firewall memblokir traffic ilegal
Enkripsi/deskripsi data
Sistem alert aktif
Ujicoba sistem (20%):
Simulasi serangan & mitigasi

Panduan Teknis
Environment yang Direkomendasikan
Server:
OS: Ubuntu 22.04 LTS
Spesifikasi: 2 CPU, 4GB RAM (minimal)
Virtualbox
Tools Wajib:
iptables-persistent
gpg
sqlmap
tcpdump

Referensi Pendukung
CIS Ubuntu Benchmark
OWASP Web Security Testing Guide 
Langkah-Langkah menggunakan Virtual Mesin untuk dipakai dalam mengerjakan final project :
Download bahan di : https://s.id/fpkdi 
*atau agar lebih efisien, cukup download di PC dosen dan di distribusikan lewat netsupport ke PC mahasiswa.
Buka virtualbox seperti biasa
Klik File -> Import Appliance

Kemudian muncul jendela baru, lalu klik direktori kuning dan pilih file RESPAWNSI.ova, kemudian klik open. Setelah itu klik NEXT



Setelah itu muncul jendela baru, uncheck pada bagian [import hard drives as VDI, lalu klik import.


Tunggu sampai proses import selesai

Kemudian jalankan virtual mesinnya seperti biasa


Kemudian anda akan masuk ke terminal sistem operasi ubuntu. Pada terminal ini, anda tidak akan bisa mengakses mode GUI (desktop). Gunakan user :
Login : amikom
Password : amikom

(ketika anda mengetikkan password, ketikan anda tidak akan terlihat, namun password yang anda ketikkan tetap terketik)


Kemudian akseslah sistem operasi anda seperti biasa yang anda lakukan praktikum menggunakan terminal linux.


Latar Belakang :
Anda mempunyai sebuah web server berbasis ubuntu server, servis yang digunakan adalah Apache dan Mysql.
Untuk login ke server tersebut anda bisa menggunakan login amikom dan password amikom. Pada final project ini anda harus melakukan langkah-langkah pengamanan mencakup : 
1. Hardening Server Linux
Tugas:
Konfigurasi firewall dengan kebijakan:
Blokir semua traffic kecuali yang diizinkan
Hanya mengijinkan port SSH dan port yang digunakan oleh web service
Nonaktifkan root login SSH
Mencegah serangan DDoS
2. Enkripsi Data Sensitif
Tugas:
Buat skrip backup otomatis yang mengenkripsi data dengan GnuPG terhadap file web pada /var/www/html/ ke direktori /backup/web
3. Monitoring & Deteksi Serangan
Tugas:
Buat sistem alert sederhana untuk deteksi port scanning pada VM anda. silahkan menggunakan tools apapun yang anda bisa implementasikan.

SOAL :
SUSUNLAH JAWABAN ANDA DALAM BENTUK MAKALAH, LENGKAPI JUGA DENGAN DOKUMENTASI DAN SCREENSHOOT SERTA LANGKAH-LANGKAH YANG JELAS. LENGKAPI BESERTA REFERENSI-REFERENSI YANG ANDA GUNAKAN.
DIKERJAKAN HANYA DI DALAM LAB PADA SESI PRAKTIKUM SELAMA PEKAN KE 11,12,13. LAPORAN DIPERSENTASIKAN PADA PERTEMUAN KE 14. SILAHKAN PERTANGGUNGJAWABKAN PROJECT ANDA UNTUK DINILAI. ANDA WAJIB MAMPU MENJELASKAN SETIAP INSTRUKSI BARIS PERINTAH YANG ANDA KERJAKAN TANPA CONTEKAN.
SELAMAT MENGERJAKAN FINAL PROJECT INI DENGAN METODE BELAJAR ANDA MASING-MASING. DIPERBOLEHKAN MENCARI RESOURCE DARI MANA SAJA.
