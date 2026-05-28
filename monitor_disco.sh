#!/bin/bash

# 1. Variables de configuración
UMBRAL=90
LOG_DIR="/var/log"
TMP_DIR="/tmp"
INTERVALO=5
LOG_BASE="/var/log/monitor_disco"
MAX_LOGS=7

# 2. Función log() con rotación diaria
log() {
    local FECHA_HORA
    FECHA_HORA=$(date '+%Y-%m-%d %H:%M:%S')
    local LOG_HOY="${LOG_BASE}_$(date '+%Y-%m-%d').log"
    echo "[$FECHA_HORA] $1" | tee -a "$LOG_HOY"
}

# 3. Función rotar_logs()
rotar_logs() {
    find "$(dirname "$LOG_BASE")" -name "monitor_disco_*.log" \
        -mtime +$MAX_LOGS -delete
    log "Rotación de logs: eliminados registros con más de $MAX_LOGS dias."
}

# 4. Función limpiar_tmp()
limpiar_tmp() {
    local count=0
    while IFS= read -r archivo; do
        rm -f "$archivo" && ((count++))
    done < <(find "$TMP_DIR" -maxdepth 1 -type f)
    log "/tmp: $count archivo(s) eliminado(s)."
}

# 5. Función limpiar_logs()
limpiar_logs() {
    find "$LOG_DIR" -maxdepth 1 -type f | sed 's/\.[0-9]*$//' | sed 's/\.log.*$//' | sort -u | \
    while read -r prefijo; do
        local archivos total
        archivos=$(find "$LOG_DIR" -maxdepth 1 -type f -name "$(basename "$prefijo")*" | sort -t. -k2 -n -r)
        total=$(echo "$archivos" | grep -c .)
        if [ "$total" -le 1 ]; then continue; fi
        
        echo "$archivos" | tail -n +2 | while read -r archivo; do
            rm -f "$archivo"
            log "Eliminado: $archivo"
        done
    done
}

# 6. Loop principal
log "Monitor iniciado | PID: $$ | Umbral: $UMBRAL%"
ULTIMO_DIA=$(date '+%Y-%m-%d')

while true; do
    DIA_ACTUAL=$(date '+%Y-%m-%d')
    if [ "$DIA_ACTUAL" != "$ULTIMO_DIA" ]; then
        rotar_logs 
        ULTIMO_DIA="$DIA_ACTUAL"
    fi

    USO=$(df -h / | grep -v 'Filesystem' | awk '{print $5}' | sed 's/%//')
    
    if [ "$USO" -gt "$UMBRAL" ]; then
        limpiar_tmp 
        limpiar_logs
    fi
    sleep "$INTERVALO"
done
