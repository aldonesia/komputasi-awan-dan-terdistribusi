#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Pilih SATU skenario di bawah (atau buat versi kalian sendiri, jelaskan di README.md):
#   1. Backup otomatis terjadwal
#   2. Log rotation & cleanup
#   3. Health check periodik
#
# Skeleton ini memberi kerangka umum. Isi TODO sesuai skenario pilihan kelompok.

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM baru menyala"

# TODO 1: implementasikan skenario otomasi yang kalian pilih di sini.
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
BACKUP_SCRIPT="/opt/provision/backup_job.sh"

# membuat direktori sumber & tujuan, lalu isi data simulasi jika masih kosong
mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"
if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    cat << 'EOF' > "$SOURCE_DIR/transaksi_harian.csv"
id_order,customer,nominal,status
ORD-001,Andi,125000,PAID
ORD-002,Siti,85000,PAID
EOF
    echo "APP_ENV=production" > "$SOURCE_DIR/config_internal.env"
    log "Data simulasi perusahaan berhasil dibuat di $SOURCE_DIR"
fi

# membuat script worker yang akan dijalankan berkala oleh cron
cat << 'EOF' > "$BACKUP_SCRIPT"
#!/bin/bash
set -euo pipefail
SOURCE_DIR="/data/penting"
BACKUP_DIR="/data/backup"
LOG_FILE="/opt/provision/provision.log"
TARGET="$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S)"

mkdir -p "$TARGET"
rsync -a "$SOURCE_DIR/" "$TARGET/"
echo "$(date '+%Y-%m-%d %H:%M:%S') - [CRON] Backup otomatis berhasil disimpan ke $TARGET" >> "$LOG_FILE"
EOF
chmod +x "$BACKUP_SCRIPT"

# menjalankan backup pertama kali saat VM baru menyala
INITIAL_TARGET="$BACKUP_DIR/backup-initial-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$INITIAL_TARGET"
rsync -a "$SOURCE_DIR/" "$INITIAL_TARGET/"
log "Backup inisial selesai ke $INITIAL_TARGET"

# mendaftarkan cron job (berjalan setiap 1 menit) dan jalankan daemon cron
printf "* * * * * root %s\n" "$BACKUP_SCRIPT" > /etc/cron.d/company-auto-backup
chmod 0644 /etc/cron.d/company-auto-backup
service cron start
log "Daemon cron aktif: backup otomatis terjadwal setiap 1 menit"

log "Provisioning selesai"

# menjaga container tetap hidup agar bisa diamati 
tail -n 0 -f "$LOG_FILE"