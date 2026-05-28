#!/bin/bash

# 1. Configuración inicial
DEST_DIR="/tmp/disk_test"
TOTAL_FILES=30
LOG_FILE="/tmp/sim_disk.log"
mkdir -p "$DEST_DIR"

# 2. Encabezado en log con tee
echo "==============================" | tee -a "$LOG_FILE"
echo "Inicio de simulación: $(date)" | tee -a "$LOG_FILE"
echo "==============================" | tee -a "$LOG_FILE"

# 3. Array de tamaños (MB)
SIZES=(50 100 200 150 75 300 120 80 250 400 500 600 700 1024 500 800 1024 400 2048)

# 4. Bucle de creación de archivos
for i in $(seq 1 $TOTAL_FILES); do
    SIZE=${SIZES[$((i-1))]}
    FILE="$DEST_DIR/testfile_${i}_${SIZE}mb.bin"
    
    echo "[$(date +%T)] Creando $FILE (${SIZE} MB)..." | tee -a "$LOG_FILE"
    
    # Creación del archivo usando dd
    dd if=/dev/zero of="$FILE" bs=1M count="$SIZE" status=none
    
    echo "[$(date +%T)] Uso: $(df -h "$DEST_DIR" | awk 'NR==2 {print $3" usados / "$2" total ("$5" usado)"}')" | tee -a "$LOG_FILE"
    sleep 2
done

# 5. Resumen final
echo "Simulación completada. Archivos en: $DEST_DIR"
echo "Uso final del disco:"
df -h "$DEST_DIR"
