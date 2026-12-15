#!/bin/bash

set -u

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CONFIG_FILE="$BASE_DIR/config/monitor.conf"
LOG_FILE="$BASE_DIR/logs/health.log"
ALERT_FILE="$BASE_DIR/logs/alerts.log"

mkdir -p "$BASE_DIR/logs"

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found"
    exit 2
fi

source "$CONFIG_FILE"

STATUS=0

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S %Z')] $*" | tee -a "$LOG_FILE"
}

alert() {
    log "WARNING: $*"
    echo "[$(date '+%Y-%m-%d %H:%M:%S %Z')] $*" >> "$ALERT_FILE"
    STATUS=1
}

check_cpu() {
    LOAD=$(awk '{print $1}' /proc/loadavg)
    CORES=$(nproc)

    log "CPU Load: $LOAD | CPU Cores: $CORES"
}

check_memory() {
    RAM_USAGE=$(free | awk '/^Mem:/ {printf "%.0f", ($2-$7)*100/$2}')

    log "RAM Usage: ${RAM_USAGE}%"

    if (( RAM_USAGE >= RAM_THRESHOLD )); then
        alert "High RAM usage: ${RAM_USAGE}%"
    fi
}

check_disk() {
    DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

    log "Disk Usage: ${DISK_USAGE}%"

    if (( DISK_USAGE >= DISK_THRESHOLD )); then
        alert "High disk usage: ${DISK_USAGE}%"
    fi
}

check_network() {
    if curl -fsS --max-time 5 "$CHECK_URL" -o /dev/null; then
        log "HTTP Connectivity: OK"
    else
        alert "HTTP connectivity failed"
    fi
}

log "========== HEALTH CHECK START =========="
log "Hostname: $(hostname)"
log "User: $(whoami)"

check_cpu
check_memory
check_disk
check_network

if (( STATUS == 0 )); then
    log "Overall Status: HEALTHY"
else
    log "Overall Status: WARNING"
fi

log "========== HEALTH CHECK END =========="

exit "$STATUS"
