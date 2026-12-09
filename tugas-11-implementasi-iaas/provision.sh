#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan (FoodGo)
# Skenario: Backup Otomatis Terjadwal menggunakan rsync dan cron

set -euo pipefail

LOG_FILE="/opt/provision/provision.log"
SOURCE_DIR="/data/foodgo/transaksi"
BACKUP_DIR="/data/foodgo/backup"
BACKUP_SCRIPT="/opt/provision/run_backup.sh"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" \vert{} tee -a "$LOG_FILE"
}

log "Provisioning dimulai - simulasi VM FoodGo baru menyala"

# 1. Siapkan direktori sumber dan tujuan backup
mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"

# 2. Buat simulasi data perusahaan jika folder sumber masih kosong
if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "id_order,menu,total,waktu" > "$SOURCE_DIR/laporan_penjualan.csv"
    echo "ORD-001,Ayam Geprek Sambal Matah,25000,$(date '+\%Y-\%m-\%d \%H:\%M:\%S')" >> "$SOURCE_DIR/laporan_penjualan.csv"
    echo '{"app":"foodgo-api","env":"production","db":"mysql"}' > "$SOURCE_DIR/config_server.json"
    log "Data simulasi perusahaan dibuat di $SOURCE_DIR"
fi

# 3. Buat sub-script khusus eksekusi backup agar bisa dipanggil oleh cron
cat << 'EOF' > "$BACKUP_SCRIPT"
#!/bin/bash
SOURCE_DIR="/data/foodgo/transaksi"
BACKUP_DIR="/data/foodgo/backup"
LOG_FILE="/opt/provision/provision.log"
TIMESTAMP=$(date '+%Y%m%d-%H%M%S')
TARGET="$BACKUP_DIR/backup-$TIMESTAMP"

mkdir -p "$TARGET"
rsync -a "$SOURCE_DIR/" "$TARGET/"
echo "$(date '+%Y-%m-%d %H:%M:%S') - [AUTO-BACKUP] Berhasil menyalin data ke $TARGET" >> "$LOG_FILE"
EOF

chmod +x "$BACKUP_SCRIPT"

# 4. Jalankan backup inisial pertama kali saat VM menyala
log "Menjalankan backup inisial pertama kali..."
"$BACKUP_SCRIPT"

# 5. Daftarkan jadwal cron (setiap 1 menit untuk keperluan simulasi/pengujian)
echo "* * * * * root $BACKUP_SCRIPT" > /etc/cron.d/foodgo-backup
chmod 0644 /etc/cron.d/foodgo-backup

# 6. Jalankan service cron di background
service cron start
log "Service cron aktif - backup otomatis dijadwalkan setiap 1 menit"
log "Provisioning selesai"

# 7. Jaga container tetap hidup sambil menampilkan log secara real-time
tail -f "$LOG_FILE"