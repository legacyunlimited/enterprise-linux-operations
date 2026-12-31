#!/bin/bash

set -o pipefail
export LC_ALL=C

LOG_FILE="$HOME/health.log"
overall_status=0

# Create the log file if necessary.
if ! touch "$LOG_FILE"; then
    echo "ERROR: Cannot create monitoring log." >&2
    exit 2
fi

# Write timestamped messages.
log() {
    local timestamp
    timestamp=$(date -u '+%Y-%m-%d %H:%M:%S UTC')

    if ! echo "[$timestamp] $1" | tee -a "$LOG_FILE"; then
        echo "ERROR: Logging failed." >&2
        overall_status=2
    fi
}

# Retain the highest severity.
update_status() {
    local result="$1"

    if [ "$result" -gt "$overall_status" ]; then
        overall_status="$result"
    fi
}

# Check resources where high utilization is bad.
check_utilization() {
    local resource="$1"
    local usage="$2"

    if [[ ! "$usage" =~ ^[0-9]+$ ]]; then
        log "[CRITICAL] Unable to measure $resource."
        return 2
    elif [ "$usage" -ge 90 ]; then
        log "[CRITICAL] $resource utilization: $usage%"
        return 2
    elif [ "$usage" -ge 80 ]; then
        log "[WARNING] $resource utilization: $usage%"
        return 1
    else
        log "[OK] $resource utilization: $usage%"
        return 0
    fi
}

# Check available memory.
check_memory() {
    local available_pct="$1"

    if [[ ! "$available_pct" =~ ^[0-9]+$ ]]; then
        log "[CRITICAL] Unable to measure memory."
        return 2
    elif [ "$available_pct" -lt 10 ]; then
        log "[CRITICAL] Available memory: $available_pct%"
        return 2
    elif [ "$available_pct" -lt 20 ]; then
        log "[WARNING] Available memory: $available_pct%"
        return 1
    else
        log "[OK] Available memory: $available_pct%"
        return 0
    fi
}

log "================================"
log "INFRASTRUCTURE HEALTH ASSESSMENT"
log "Hostname: $(hostname)"
log "================================"

# Disk utilization.
disk_usage=$(df -P / | awk 'NR==2 {print $5}' | tr -d '%') || disk_usage=""

check_utilization Disk "$disk_usage"
update_status $?

# Inode utilization.
inode_usage=$(df -Pi / | awk 'NR==2 {print $5}' | tr -d '%') || inode_usage=""

check_utilization Inode "$inode_usage"
update_status $?

# Memory utilization.
memory_stats=$(free -m) || memory_stats=""

total_memory=$(echo "$memory_stats" | awk 'NR==2 {print $2}')
available_memory=$(echo "$memory_stats" | awk 'NR==2 {print $7}')

memory_available_pct=""

if [[ "$total_memory" =~ ^[0-9]+$ ]] &&
   [[ "$available_memory" =~ ^[0-9]+$ ]] &&
   [ "$total_memory" -gt 0 ]; then
    memory_available_pct=$((available_memory * 100 / total_memory))
fi

check_memory "$memory_available_pct"
update_status $?

# CPU non-idle percentage.
cpu_idle=$(vmstat 1 2 | tail -n 1 | awk '{print $15}') || cpu_idle=""

cpu_usage=""

if [[ "$cpu_idle" =~ ^[0-9]+$ ]] &&
   [ "$cpu_idle" -le 100 ]; then
    cpu_usage=$((100 - cpu_idle))
fi

check_utilization "CPU non-idle" "$cpu_usage"
update_status $?

# Nginx service availability.
if systemctl is-active --quiet nginx; then
    log "[OK] Nginx is running."
else
    log "[CRITICAL] Nginx is not running."
    update_status 2
fi

# HTTP availability.
if http_status=$(curl -sS -o /dev/null --max-time 5 -w '%{http_code}' http://localhost); then
    if [ "$http_status" = "200" ]; then
        log "[OK] HTTP response: $http_status"
    else
        log "[CRITICAL] HTTP response: $http_status"
        update_status 2
    fi
else
    log "[CRITICAL] HTTP connection failed."
    update_status 2
fi

# Report overall infrastructure health.
if [ "$overall_status" -eq 2 ]; then
    log "Overall status: CRITICAL"
elif [ "$overall_status" -eq 1 ]; then
    log "Overall status: WARNING"
else
    log "Overall status: HEALTHY"
fi

log "================================"

exit "$overall_status"
